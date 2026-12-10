# hai · HDW 表模型

由 hdw-163 MCP 直读 `HOSPITAL_HDW_GA2604` / schema `public` catalog 生成，共 40 张表。

| 表 | 字段数 | 表注释 |
| --- | ---: | --- |
| [hai_dict](hai_dict.md) | 26 | HAI常用字典表 |
| [hai_dict_drug_usage](hai_dict_drug_usage.md) | 15 | HAI药品用法表 |
| [hai_dict_hai_hospital](hai_dict_hai_hospital.md) | 25 | HAI院感业务字典表(医院) |
| [hai_dict_org_info](hai_dict_org_info.md) | 30 | HAI组织机构信息表 |
| [hai_dict_user_role_map](hai_dict_user_role_map.md) | 16 | HAI用户角色映象表 |
| [hai_hhm_check_info](hai_hhm_check_info.md) | 44 | 手卫生调查数据 |
| [hai_inp_antibiosis_med_purpose](hai_inp_antibiosis_med_purpose.md) | 25 | 抗菌药物用药目的 |
| [hai_inp_antibiosis_med_use](hai_inp_antibiosis_med_use.md) | 44 | 抗菌药物使用记录 |
| [hai_inp_base](hai_inp_base.md) | 59 | 住院患者基本信息表 |
| [hai_inp_clin_order](hai_inp_clin_order.md) | 55 | 住院患者医嘱信息表 |
| [hai_inp_dx](hai_inp_dx.md) | 29 | 住院患者诊断数据表 |
| [hai_inp_encounter](hai_inp_encounter.md) | 44 | 住院患者就诊信息表 |
| [hai_inp_lis_inspection_record](hai_inp_lis_inspection_record.md) | 35 | 住院检验送检记录表 |
| [hai_inp_microbial_result](hai_inp_microbial_result.md) | 39 | 住院微生物结果主表 |
| [hai_inp_microbial_result_dtl](hai_inp_microbial_result_dtl.md) | 28 | 住院微生物结果明细表 |
| [hai_inp_record_antibiosis_med](hai_inp_record_antibiosis_med.md) | 21 | 患者抗菌药物量化信息 |
| [hai_inp_record_in_hosp](hai_inp_record_in_hosp.md) | 22 | 患者在院情况量化 |
| [hai_inp_record_lis_microbial](hai_inp_record_lis_microbial.md) | 22 | 患者微生物检验量化信息 |
| [hai_inp_record_pipe](hai_inp_record_pipe.md) | 22 | 患者三管量化信息 |
| [hai_inp_resis_mchan](hai_inp_resis_mchan.md) | 25 | 住院多重耐药菌结果表 |
| [hai_inp_resis_mchan_record](hai_inp_resis_mchan_record.md) | 35 | 住院多重耐药菌结果标记表 |
| [hai_inp_surgery_final](hai_inp_surgery_final.md) | 69 | 住院患者最终手术信息表 |
| [hai_qctag_case_rpt](hai_qctag_case_rpt.md) | 61 | 院感专项_院内感染报病卡 |
| [hai_qctag_dial_rec](hai_qctag_dial_rec.md) | 48 | 院感专项_院内透析记录 |
| [hai_qctag_hhm_check](hai_qctag_hhm_check.md) | 36 | 院感专项_手卫生调查表 |
| [hai_qctag_hrc](hai_qctag_hrc.md) | 35 | 院感专项_人员配置统计 |
| [hai_qctag_inp_enc](hai_qctag_inp_enc.md) | 52 | 院感专项_住院就诊记录表 |
| [hai_qctag_inp_oper](hai_qctag_inp_oper.md) | 51 | 院感专项_手术操作业务表 |
| [hai_qctag_pat_rec](hai_qctag_pat_rec.md) | 52 | 院感专项_患者在院台账记录 |
| [hai_report_antibiosis](hai_report_antibiosis.md) | 30 | 院感报告卡抗菌药物信息 |
| [hai_report_base](hai_report_base.md) | 51 | 院感报告卡填报信息 |
| [hai_report_lis](hai_report_lis.md) | 32 | 院感报告卡检验信息表 |
| [hai_report_main](hai_report_main.md) | 59 | 报告卡填报信息主表 |
| [hai_report_ris](hai_report_ris.md) | 23 | 院感报告卡检查信息 |
| [hai_report_surgery](hai_report_surgery.md) | 29 | 院感报告卡手术信息 |
| [hai_report_table_cell_detail](hai_report_table_cell_detail.md) | 19 | 报告卡表格数据明细表 |
| [hai_report_table_column_detail](hai_report_table_column_detail.md) | 17 | 报告卡类型明细表 |
| [hai_rpt_hand_hygiene](hai_rpt_hand_hygiene.md) | 39 | 院感统计接口表-手卫生依从性 |
| [hai_rpt_interface_adm](hai_rpt_interface_adm.md) | 108 | 院感统计接口表-在院患者(含当期出院) |
| [hai_rpt_interface_dis](hai_rpt_interface_dis.md) | 122 | 院感统计接口表-当期出院患者 |
