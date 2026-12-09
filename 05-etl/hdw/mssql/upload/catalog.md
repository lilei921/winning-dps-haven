# SQL Server · upload 公版资产清单

来源：V6.0.2612 原始发版批次，当前收录 50 份原生 Excel。作业名由导出文件名去除时间戳得到，业务分类沿用原目录，作业 ID 取自对应原生 Excel 的「作业」Sheet 中「主键id」，已逐一核对作业名称；Task、源目标关系和运行结果尚未核实。此表为已收录发版文件范围，不代表全部应发作业或已部署状态。

源目标表声明见 [原 Excel 对应 Sheet 文本](../../catalog-upload.md)；该声明的版本及数据库覆盖待核实，不作为本方言的已核实依赖。后续根据实际导出或 UAT 核实补充本清单的真实 Job / 目标表 / 来源表关系；不得将原声明直接复制为两套方言事实。采集样例不是本批次发版文件，不在此表统计。

| 作业（文件名） | 作业ID | 原业务分类 | 发版原生配置 |
| --- | --- | --- | --- |
| WN_DataUpLoad-质量指标注册 | `431034040129677312` | BI数据接口 | [WN_DataUpLoad-质量指标注册_20261126.xlsx](WN_DataUpLoad-%E8%B4%A8%E9%87%8F%E6%8C%87%E6%A0%87%E6%B3%A8%E5%86%8C/WN_DataUpLoad-%E8%B4%A8%E9%87%8F%E6%8C%87%E6%A0%87%E6%B3%A8%E5%86%8C_20261126.xlsx) |
| WN_DataUpLoad-DRGS首页 | `380581995606931456` | DRGS首页 | [WN_DataUpLoad-DRGS首页_20261126.xlsx](WN_DataUpLoad-DRGS%E9%A6%96%E9%A1%B5/WN_DataUpLoad-DRGS%E9%A6%96%E9%A1%B5_20261126.xlsx) |
| WN_DataUpLoad-产科就诊 | `380564527974938624` | HIS | [WN_DataUpLoad-产科就诊_20261126.xlsx](WN_DataUpLoad-%E4%BA%A7%E7%A7%91%E5%B0%B1%E8%AF%8A/WN_DataUpLoad-%E4%BA%A7%E7%A7%91%E5%B0%B1%E8%AF%8A_20261126.xlsx) |
| WN_DataUpLoad-住院就诊 | `380583256179832832` | HIS | [WN_DataUpLoad-住院就诊_20261126.xlsx](WN_DataUpLoad-%E4%BD%8F%E9%99%A2%E5%B0%B1%E8%AF%8A/WN_DataUpLoad-%E4%BD%8F%E9%99%A2%E5%B0%B1%E8%AF%8A_20261126.xlsx) |
| WN_DataUpLoad-分诊候诊 | `484787284217856` | HIS | [WN_DataUpLoad-分诊候诊_20261126.xlsx](WN_DataUpLoad-%E5%88%86%E8%AF%8A%E5%80%99%E8%AF%8A/WN_DataUpLoad-%E5%88%86%E8%AF%8A%E5%80%99%E8%AF%8A_20261126.xlsx) |
| WN_DataUpLoad-排班号源 | `496336481687664642` | HIS | [WN_DataUpLoad-排班号源_20261126.xlsx](WN_DataUpLoad-%E6%8E%92%E7%8F%AD%E5%8F%B7%E6%BA%90/WN_DataUpLoad-%E6%8E%92%E7%8F%AD%E5%8F%B7%E6%BA%90_20261126.xlsx) |
| WN_DataUpLoad-门诊就诊 | `383308327029798912` | HIS | [WN_DataUpLoad-门诊就诊_20261126.xlsx](WN_DataUpLoad-%E9%97%A8%E8%AF%8A%E5%B0%B1%E8%AF%8A/WN_DataUpLoad-%E9%97%A8%E8%AF%8A%E5%B0%B1%E8%AF%8A_20261126.xlsx) |
| WN_DataUpLoad-HRP职工 | `380376090579793920` | HRP职工 | [WN_DataUpLoad-HRP职工_20261126.xlsx](WN_DataUpLoad-HRP%E8%81%8C%E5%B7%A5/WN_DataUpLoad-HRP%E8%81%8C%E5%B7%A5_20261126.xlsx) |
| WN_DataUpLoad-不良事件 | `480536274110244864` | 不良事件 | [WN_DataUpLoad-不良事件_20261126.xlsx](WN_DataUpLoad-%E4%B8%8D%E8%89%AF%E4%BA%8B%E4%BB%B6/WN_DataUpLoad-%E4%B8%8D%E8%89%AF%E4%BA%8B%E4%BB%B6_20261126.xlsx) |
| WN_DataUpLoad-申请单 | `386287065090717696` | 临床域 | [WN_DataUpLoad-申请单_20261126.xlsx](WN_DataUpLoad-%E7%94%B3%E8%AF%B7%E5%8D%95/WN_DataUpLoad-%E7%94%B3%E8%AF%B7%E5%8D%95_20261126.xlsx) |
| WN_DataUpLoad-诊断 | `383351693314586624` | 临床域 | [WN_DataUpLoad-诊断_20261126.xlsx](WN_DataUpLoad-%E8%AF%8A%E6%96%AD/WN_DataUpLoad-%E8%AF%8A%E6%96%AD_20261126.xlsx) |
| WN_DataUpload-会诊信息 | `454598562882775043` | 临床域 | [WN_DataUpload-会诊信息_20261126.xlsx](WN_DataUpload-%E4%BC%9A%E8%AF%8A%E4%BF%A1%E6%81%AF/WN_DataUpload-%E4%BC%9A%E8%AF%8A%E4%BF%A1%E6%81%AF_20261126.xlsx) |
| WN_DataUpload-住院医嘱 | `405429538907977729` | 临床域 | [WN_DataUpload-住院医嘱_20261126.xlsx](WN_DataUpload-%E4%BD%8F%E9%99%A2%E5%8C%BB%E5%98%B1/WN_DataUpload-%E4%BD%8F%E9%99%A2%E5%8C%BB%E5%98%B1_20261126.xlsx) |
| WN_DataUpload-门诊医嘱 | `453262250380617731` | 临床域 | [WN_DataUpload-门诊医嘱_20261126.xlsx](WN_DataUpload-%E9%97%A8%E8%AF%8A%E5%8C%BB%E5%98%B1/WN_DataUpload-%E9%97%A8%E8%AF%8A%E5%8C%BB%E5%98%B1_20261126.xlsx) |
| WN_DataUpLoad-体检信息 | `360716584304474112` | 体检信息 | [WN_DataUpLoad-体检信息_20261126.xlsx](WN_DataUpLoad-%E4%BD%93%E6%A3%80%E4%BF%A1%E6%81%AF/WN_DataUpLoad-%E4%BD%93%E6%A3%80%E4%BF%A1%E6%81%AF_20261126.xlsx) |
| WN_DataUpLoad-单病种 | `380566325418752000` | 单病种字典 | [WN_DataUpLoad-单病种_20261126.xlsx](WN_DataUpLoad-%E5%8D%95%E7%97%85%E7%A7%8D/WN_DataUpLoad-%E5%8D%95%E7%97%85%E7%A7%8D_20261126.xlsx) |
| WN_DataUpLoad-急诊三中心 | `380580451566188544` | 急诊三中心 | [WN_DataUpLoad-急诊三中心_20261126.xlsx](WN_DataUpLoad-%E6%80%A5%E8%AF%8A%E4%B8%89%E4%B8%AD%E5%BF%83/WN_DataUpLoad-%E6%80%A5%E8%AF%8A%E4%B8%89%E4%B8%AD%E5%BF%83_20261126.xlsx) |
| WN_DataUpLoad-急诊信息 | `379613035952568320` | 急诊三中心 | [WN_DataUpLoad-急诊信息_20261126.xlsx](WN_DataUpLoad-%E6%80%A5%E8%AF%8A%E4%BF%A1%E6%81%AF/WN_DataUpLoad-%E6%80%A5%E8%AF%8A%E4%BF%A1%E6%81%AF_20261126.xlsx) |
| WN_DataUpLoad-患者域 | `383185396475852801` | 患者域 | [WN_DataUpLoad-患者域_20261126.xlsx](WN_DataUpLoad-%E6%82%A3%E8%80%85%E5%9F%9F/WN_DataUpLoad-%E6%82%A3%E8%80%85%E5%9F%9F_20261126.xlsx) |
| WN_DataUpLoad-患者满意度 | `447329154640635907` | 患者域 | [WN_DataUpLoad-患者满意度_20261126.xlsx](WN_DataUpLoad-%E6%82%A3%E8%80%85%E6%BB%A1%E6%84%8F%E5%BA%A6/WN_DataUpLoad-%E6%82%A3%E8%80%85%E6%BB%A1%E6%84%8F%E5%BA%A6_20261126.xlsx) |
| WN_DataUpLoad-手术麻醉 | `360706203368519681` | 手术麻醉 | [WN_DataUpLoad-手术麻醉_20261126.xlsx](WN_DataUpLoad-%E6%89%8B%E6%9C%AF%E9%BA%BB%E9%86%89/WN_DataUpLoad-%E6%89%8B%E6%9C%AF%E9%BA%BB%E9%86%89_20261126.xlsx) |
| WN_DataUpLoad-临床路径 | `382947375830759424` | 执行域 | [WN_DataUpLoad-临床路径_20261126.xlsx](WN_DataUpLoad-%E4%B8%B4%E5%BA%8A%E8%B7%AF%E5%BE%84/WN_DataUpLoad-%E4%B8%B4%E5%BA%8A%E8%B7%AF%E5%BE%84_20261126.xlsx) |
| WN_DataUpLoad-危急处置 | `379279308403734528` | 执行域 | [WN_DataUpLoad-危急处置_20261126.xlsx](WN_DataUpLoad-%E5%8D%B1%E6%80%A5%E5%A4%84%E7%BD%AE/WN_DataUpLoad-%E5%8D%B1%E6%80%A5%E5%A4%84%E7%BD%AE_20261126.xlsx) |
| WN_DataUpLoad-移动护理 | `444019723425277955` | 执行域 | [WN_DataUpLoad-移动护理_20261126.xlsx](WN_DataUpLoad-%E7%A7%BB%E5%8A%A8%E6%8A%A4%E7%90%86/WN_DataUpLoad-%E7%A7%BB%E5%8A%A8%E6%8A%A4%E7%90%86_20261126.xlsx) |
| WN_DataUpLoad-检查信息 | `362164458582145025` | 检查信息 | [WN_DataUpLoad-检查信息_20261126.xlsx](WN_DataUpLoad-%E6%A3%80%E6%9F%A5%E4%BF%A1%E6%81%AF/WN_DataUpLoad-%E6%A3%80%E6%9F%A5%E4%BF%A1%E6%81%AF_20261126.xlsx) |
| WN_DataUpLoad-病理信息 | `462219200664991747` | 检查信息 | [WN_DataUpLoad-病理信息_20261126.xlsx](WN_DataUpLoad-%E7%97%85%E7%90%86%E4%BF%A1%E6%81%AF/WN_DataUpLoad-%E7%97%85%E7%90%86%E4%BF%A1%E6%81%AF_20261126.xlsx) |
| WN_DataUpLoad-检验信息 | `360712192700413953` | 检验信息 | [WN_DataUpLoad-检验信息_20261126.xlsx](WN_DataUpLoad-%E6%A3%80%E9%AA%8C%E4%BF%A1%E6%81%AF/WN_DataUpLoad-%E6%A3%80%E9%AA%8C%E4%BF%A1%E6%81%AF_20261126.xlsx) |
| WN_DataUpLoad-治疗信息 | `388932745617700865` | 治疗域 | [WN_DataUpLoad-治疗信息_20261126.xlsx](WN_DataUpLoad-%E6%B2%BB%E7%96%97%E4%BF%A1%E6%81%AF/WN_DataUpLoad-%E6%B2%BB%E7%96%97%E4%BF%A1%E6%81%AF_20261126.xlsx) |
| WN_DataUpLoad-透析治疗 | `379799673756416001` | 治疗域 | [WN_DataUpLoad-透析治疗_20261126.xlsx](WN_DataUpLoad-%E9%80%8F%E6%9E%90%E6%B2%BB%E7%96%97/WN_DataUpLoad-%E9%80%8F%E6%9E%90%E6%B2%BB%E7%96%97_20261126.xlsx) |
| WN_DataUpLoad-药品管理 | `384241200368941056` | 物品域 | [WN_DataUpLoad-药品管理_20261126.xlsx](WN_DataUpLoad-%E8%8D%AF%E5%93%81%E7%AE%A1%E7%90%86/WN_DataUpLoad-%E8%8D%AF%E5%93%81%E7%AE%A1%E7%90%86_20261126.xlsx) |
| WN_DataUpLoad-病案信息 | `380578765791524864` | 病案信息 | [WN_DataUpLoad-病案信息_20261126.xlsx](WN_DataUpLoad-%E7%97%85%E6%A1%88%E4%BF%A1%E6%81%AF/WN_DataUpLoad-%E7%97%85%E6%A1%88%E4%BF%A1%E6%81%AF_20261126.xlsx) |
| WN_DataUpLoad-处方点评 | `379659466696521728` | 药师审核 | [WN_DataUpLoad-处方点评_20261126.xlsx](WN_DataUpLoad-%E5%A4%84%E6%96%B9%E7%82%B9%E8%AF%84/WN_DataUpLoad-%E5%A4%84%E6%96%B9%E7%82%B9%E8%AF%84_20261126.xlsx) |
| WN_DataUpLoad-药师审核 | `380564405568370688` | 药师审核 | [WN_DataUpLoad-药师审核_20261126.xlsx](WN_DataUpLoad-%E8%8D%AF%E5%B8%88%E5%AE%A1%E6%A0%B8/WN_DataUpLoad-%E8%8D%AF%E5%B8%88%E5%AE%A1%E6%A0%B8_20261126.xlsx) |
| WN_DataUpLoad-临床文档 | `431228889910994944` | 记录域 | [WN_DataUpLoad-临床文档_20261126.xlsx](WN_DataUpLoad-%E4%B8%B4%E5%BA%8A%E6%96%87%E6%A1%A3/WN_DataUpLoad-%E4%B8%B4%E5%BA%8A%E6%96%87%E6%A1%A3_20261126.xlsx) |
| WN_DataUpLoad-住院病历 | `395233731076388865` | 记录域 | [WN_DataUpLoad-住院病历_20261126.xlsx](WN_DataUpLoad-%E4%BD%8F%E9%99%A2%E7%97%85%E5%8E%86/WN_DataUpLoad-%E4%BD%8F%E9%99%A2%E7%97%85%E5%8E%86_20261126.xlsx) |
| WN_DataUpLoad-急诊病历 | `395233780468512769` | 记录域 | [WN_DataUpLoad-急诊病历_20261126.xlsx](WN_DataUpLoad-%E6%80%A5%E8%AF%8A%E7%97%85%E5%8E%86/WN_DataUpLoad-%E6%80%A5%E8%AF%8A%E7%97%85%E5%8E%86_20261126.xlsx) |
| WN_DataUpLoad-护理文书 | `363512253679368192` | 记录域 | [WN_DataUpLoad-护理文书_20261126.xlsx](WN_DataUpLoad-%E6%8A%A4%E7%90%86%E6%96%87%E4%B9%A6/WN_DataUpLoad-%E6%8A%A4%E7%90%86%E6%96%87%E4%B9%A6_20261126.xlsx) |
| WN_DataUpLoad-护理防护 | `391300123001321472` | 记录域 | [WN_DataUpLoad-护理防护_20261126.xlsx](WN_DataUpLoad-%E6%8A%A4%E7%90%86%E9%98%B2%E6%8A%A4/WN_DataUpLoad-%E6%8A%A4%E7%90%86%E9%98%B2%E6%8A%A4_20261126.xlsx) |
| WN_DataUpLoad-门急诊诊疗信息页 | `405427099366553601` | 记录域 | [WN_DataUpLoad-门急诊诊疗信息页_20261126.xlsx](WN_DataUpLoad-%E9%97%A8%E6%80%A5%E8%AF%8A%E8%AF%8A%E7%96%97%E4%BF%A1%E6%81%AF%E9%A1%B5/WN_DataUpLoad-%E9%97%A8%E6%80%A5%E8%AF%8A%E8%AF%8A%E7%96%97%E4%BF%A1%E6%81%AF%E9%A1%B5_20261126.xlsx) |
| WN_DataUpLoad-门诊病历 | `395233756846192641` | 记录域 | [WN_DataUpLoad-门诊病历_20261126.xlsx](WN_DataUpLoad-%E9%97%A8%E8%AF%8A%E7%97%85%E5%8E%86/WN_DataUpLoad-%E9%97%A8%E8%AF%8A%E7%97%85%E5%8E%86_20261126.xlsx) |
| WN_DataUpLoad-物资字典 | `475387587574884354` | 设备物资 | [WN_DataUpLoad-物资字典_20261126.xlsx](WN_DataUpLoad-%E7%89%A9%E8%B5%84%E5%AD%97%E5%85%B8/WN_DataUpLoad-%E7%89%A9%E8%B5%84%E5%AD%97%E5%85%B8_20261126.xlsx) |
| WN_DataUpLoad-物资库存 | `475387527445342210` | 设备物资 | [WN_DataUpLoad-物资库存_20261126.xlsx](WN_DataUpLoad-%E7%89%A9%E8%B5%84%E5%BA%93%E5%AD%98/WN_DataUpLoad-%E7%89%A9%E8%B5%84%E5%BA%93%E5%AD%98_20261126.xlsx) |
| WN_DataUpLoad-药品库存 | `475382530250893314` | 设备物资 | [WN_DataUpLoad-药品库存_20261126.xlsx](WN_DataUpLoad-%E8%8D%AF%E5%93%81%E5%BA%93%E5%AD%98/WN_DataUpLoad-%E8%8D%AF%E5%93%81%E5%BA%93%E5%AD%98_20261126.xlsx) |
| WN_DataUpLoad-设备管理 | `475387441545996291` | 设备物资 | [WN_DataUpLoad-设备管理_20261126.xlsx](WN_DataUpLoad-%E8%AE%BE%E5%A4%87%E7%AE%A1%E7%90%86/WN_DataUpLoad-%E8%AE%BE%E5%A4%87%E7%AE%A1%E7%90%86_20261126.xlsx) |
| WN_DataUpLoad-费用信息 | `384238022093142017` | 费用域 | [WN_DataUpLoad-费用信息_20261126.xlsx](WN_DataUpLoad-%E8%B4%B9%E7%94%A8%E4%BF%A1%E6%81%AF/WN_DataUpLoad-%E8%B4%B9%E7%94%A8%E4%BF%A1%E6%81%AF_20261126.xlsx) |
| WN_DataUpLoad-输血信息 | `362160618881382401` | 输血信息 | [WN_DataUpLoad-输血信息_20261126.xlsx](WN_DataUpLoad-%E8%BE%93%E8%A1%80%E4%BF%A1%E6%81%AF/WN_DataUpLoad-%E8%BE%93%E8%A1%80%E4%BF%A1%E6%81%AF_20261126.xlsx) |
| WN_DataUpLoad-重症体征 | `379088465826904065` | 重症体征 | [WN_DataUpLoad-重症体征_20261126.xlsx](WN_DataUpLoad-%E9%87%8D%E7%97%87%E4%BD%93%E5%BE%81/WN_DataUpLoad-%E9%87%8D%E7%97%87%E4%BD%93%E5%BE%81_20261126.xlsx) |
| WN_DataUpLoad-院感信息 | `379288319245121537` | 院感信息 | [WN_DataUpLoad-院感信息_20261126.xlsx](WN_DataUpLoad-%E9%99%A2%E6%84%9F%E4%BF%A1%E6%81%AF/WN_DataUpLoad-%E9%99%A2%E6%84%9F%E4%BF%A1%E6%81%AF_20261126.xlsx) |
| WN_DataUpLoad-随访 | `490969323050858498` | 随访 | [WN_DataUpLoad-随访_20261126.xlsx](WN_DataUpLoad-%E9%9A%8F%E8%AE%BF/WN_DataUpLoad-%E9%9A%8F%E8%AE%BF_20261126.xlsx) |
| WN_DataUpLoad-高值耗材使用记录 | `380565638223984640` | 高值耗材使用记录 | [WN_DataUpLoad-高值耗材使用记录_20261126.xlsx](WN_DataUpLoad-%E9%AB%98%E5%80%BC%E8%80%97%E6%9D%90%E4%BD%BF%E7%94%A8%E8%AE%B0%E5%BD%95/WN_DataUpLoad-%E9%AB%98%E5%80%BC%E8%80%97%E6%9D%90%E4%BD%BF%E7%94%A8%E8%AE%B0%E5%BD%95_20261126.xlsx) |
