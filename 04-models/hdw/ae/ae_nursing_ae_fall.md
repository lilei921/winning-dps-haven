# ae_nursing_ae_fall

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `ae_nursing_ae_fall` |
| 对象类型 | TABLE |
| 表注释 | 护理不良事件_跌倒事件 |
| 字段数 | 188 |
| 主键 | `ae_nursing_ae_fall_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `ae_nursing_ae_fall_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `event_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `event_date_type` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 4 | `event_place` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 5 | `event_service_type` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 6 | `event_level` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 7 | `event_level1_type` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 8 | `event_location` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 9 | `event_pat_status` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 10 | `treat_condition` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 11 | `physical_performance` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 12 | `general_accompany_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 13 | `event_accompany_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 14 | `accompany_condition` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 15 | `past_disea_hx` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `fall_hx` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 17 | `consciousness` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 18 | `bone_muscle` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 19 | `take_med_condition` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `sleep_condition` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 21 | `excretion_condition` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 22 | `other_condition` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `fall_score_method` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 24 | `high_risk_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `bed_rail_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `bed_rail_use_desc` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 27 | `floor_condition` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 28 | `indoor_brightness` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 29 | `clothes_shoes` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 30 | `accessibility` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 31 | `pager` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 32 | `restraint_belt` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 33 | `body_temp` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 34 | `pulse_rate` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 35 | `breath_rate` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 36 | `bld_pressure` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 37 | `aft_fall_injury_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `aft_fall_severity_level` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 39 | `aspiration_injury_level` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 40 | `aft_fall_handle` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 41 | `aft_event_activity` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 42 | `aft_event_other_activity` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 43 | `factor_phys_behave` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 44 | `factor_other_phys` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 45 | `factor_work_process` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 46 | `factor_work_process_comment` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 47 | `factor_personal` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 48 | `factor_personal_comment` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 49 | `factor_facility` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 50 | `factor_facility_comment` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 51 | `factor_environment` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 52 | `factor_environment_comment` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 53 | `factor_drug` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 54 | `factor_drug_comment` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 55 | `factor_other` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 56 | `intervention_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 57 | `intervention_no_comment` | text | — | — | — | 否 | 否 | — | — |
| 58 | `intervention_med` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 59 | `intervention_med_comment` | text | — | — | — | 否 | 否 | — | — |
| 60 | `intervention_other` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 61 | `intervention_other_comment` | text | — | — | — | 否 | 否 | — | — |
| 62 | `evaluation_score` | text | — | — | — | 否 | 否 | — | — |
| 63 | `injury_prognosis` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 64 | `fall_event_injury_level` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 65 | `other_fall_score_method` | text | — | — | — | 否 | 否 | — | — |
| 66 | `other_event_location` | text | — | — | — | 否 | 否 | — | — |
| 67 | `other_event_pat_status` | text | — | — | — | 否 | 否 | — | — |
| 68 | `other_physical_performance` | text | — | — | — | 否 | 否 | — | — |
| 69 | `other_treat_condition` | text | — | — | — | 否 | 否 | — | — |
| 70 | `other_consciousness` | text | — | — | — | 否 | 否 | — | — |
| 71 | `other_accompany_condition` | text | — | — | — | 否 | 否 | — | — |
| 72 | `other_take_med_condition` | text | — | — | — | 否 | 否 | — | — |
| 73 | `other_sleep_condition` | text | — | — | — | 否 | 否 | — | — |
| 74 | `other_accessibility` | text | — | — | — | 否 | 否 | — | — |
| 75 | `other_restraint_belt` | text | — | — | — | 否 | 否 | — | — |
| 76 | `other_handle` | text | — | — | — | 否 | 否 | — | — |
| 77 | `injury_site` | text | — | — | — | 否 | 否 | — | — |
| 78 | `inp_pat_daily_assess` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 79 | `pat_reassess` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 80 | `nursing_plan` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 81 | `fall_assess_tool` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 82 | `jhryfxpf` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 83 | `jhryfxdj1` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 84 | `jhzjfxpf` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 85 | `jhryfxdj2` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 86 | `jhddsfxpf` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 87 | `jhryfxdj3` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 88 | `jhpg1_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 89 | `jhpg2_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 90 | `jhpg3_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 91 | `jhpg4_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 92 | `jhnl` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 93 | `jhdds` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 94 | `jhpxdbxb` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 95 | `jhsygddfxyw` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 96 | `jhhzxddg` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 97 | `jhhdnl` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 98 | `jhrz` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 99 | `jhzf` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 100 | `mryfxpf` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 101 | `mryfxdj1` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 102 | `mzjfxpf` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 103 | `mryfxdj2` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 104 | `mddsfxpf` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 105 | `mryfxdj3` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 106 | `mdds` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 107 | `mdyygyxzd` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 108 | `mxzfz` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 109 | `mjmzlgss` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 110 | `mbt` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 111 | `mrzzt` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 112 | `mzf` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 113 | `hryfxpf` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 114 | `hryfxdj1` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 115 | `hzjfxpf` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 116 | `hryfxdj2` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 117 | `hddsfxpf` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 118 | `hryfxdj3` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 119 | `hysmh` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 120 | `hyyzt` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 121 | `hpxfsgb` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 122 | `htyxy` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 123 | `hxb` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 124 | `hfykdxyw` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 125 | `hfybedzlyw` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 126 | `hxzcs` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 127 | `hzf` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 128 | `tryfxpf` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 129 | `tryfxdj1` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 130 | `tzjfxpf` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 131 | `tryfxdj2` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 132 | `tddsfxpf` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 133 | `tryfxdj3` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 134 | `tzf` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 135 | `tddzyhzyqjdd` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 136 | `tzdbahxw` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 137 | `tsjzayxsh` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 138 | `txypfscs` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 139 | `thdqnl` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 140 | `sfzcdd` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 141 | `xgys` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 142 | `hzys1` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 143 | `hzys2` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 144 | `ywlb` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 145 | `hzys3` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 146 | `hzys4` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 147 | `hzys5` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 148 | `hzys6` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 149 | `hzys7` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 150 | `hjys1` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 151 | `hjys2` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 152 | `hjys3` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 153 | `hjys4` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 154 | `hjys5` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 155 | `hjys6` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 156 | `hjys7` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 157 | `hjys8` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 158 | `hjys9` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 159 | `hjys10` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 160 | `hjys11` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 161 | `hjys12` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 162 | `hjys13` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 163 | `hjys14` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 164 | `hjys15` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 165 | `hjys16` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 166 | `hjys17` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 167 | `jyys1` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 168 | `jyys2` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 169 | `jyys3` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 170 | `jyys4` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 171 | `jyys5` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 172 | `jyys6` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 173 | `jyys7` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 174 | `jyys8` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 175 | `sd` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 176 | `pcjgsj` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 177 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 178 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 179 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 180 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 181 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 182 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 183 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 184 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 185 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 186 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 187 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 188 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；188 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
