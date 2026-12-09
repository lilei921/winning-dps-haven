# HDW 公版作业表清单 · winex

原始 Sheet：winex；版本及原件见 [发版清单入口](README.md)。对应集成类别：[winex/](../winex/)（仅分类对应，不代表已核实每个 Job 的实现）。

共 55 个不同作业名称、247 个不同目标表名称、252 个作业—目标表条目、1494 条来源表关系（保留原有重复关系）。同一目标表条目中的来源表按原顺序逐项列示。

| 作业 | 目标表 | 来源表 |
| --- | --- | --- |
| WiNEX-临床路径 | cp&#95;exec | CLI&#95;PATH&#95;EXECUTION<br>INPATIENT&#95;ENCOUNTER<br>CLINICAL&#95;PATHWAY<br>ORGANIZATION<br>VALUE&#95;SET<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization |
| WiNEX-临床路径 | cp&#95;order | CLI&#95;PATH&#95;ORDER<br>CLI&#95;PATH&#95;EXECUTION<br>INPATIENT&#95;ENCOUNTER<br>CLI&#95;PATH&#95;ORDER&#95;ITEM<br>VALUE&#95;SET<br>ORGANIZATION<br>basedata&#95;organization |
| WiNEX-临床路径 | cp&#95;exec&#95;treat&#95;course&#95;order | CLI&#95;PATH&#95;EXEC&#95;TREAT&#95;COURSE<br>CLI&#95;PATH&#95;EXEC&#95;COURSE&#95;ORDER<br>INPATIENT&#95;ENCOUNTER<br>CLI&#95;PATH&#95;EXECUTION<br>VALUE&#95;SET<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization |
| WiNEX-临床路径 | cp&#95;exec&#95;variation | CLI&#95;PATH&#95;EXEC&#95;VARIATION<br>INPATIENT&#95;ENCOUNTER<br>CLI&#95;PATH&#95;EXECUTION<br>VALUE&#95;SET<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization |
| WiNEX-临床路径 | cp&#95;exec&#95;treat&#95;course | CLI&#95;PATH&#95;EXEC&#95;TREAT&#95;COURSE<br>CLI&#95;PATH&#95;EXECUTION<br>VALUE&#95;SET<br>ORGANIZATION<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization |
| WiNEX-临床路径 | cp&#95;treatement&#95;course | CLI&#95;PATH&#95;TREATEMENT&#95;COURSE<br>CLINICAL&#95;PATHWAY<br>CLINICAL&#95;ORDER&#95;TEMPLATE<br>EMPLOYEE&#95;INFO<br>VALUE&#95;SET<br>basedata&#95;organization |
| WiNEX-临床路径 | cp&#95;clinical&#95;order&#95;template | CLINICAL&#95;ORDER&#95;TEMPLATE<br>EMPLOYEE&#95;INFO<br>VALUE&#95;SET<br>ORGANIZATION<br>basedata&#95;organization |
| WiNEX-临床路径 | cp&#95;clinical&#95;order | TPL&#95;CLINICAL&#95;ORDER&#95;ORDER<br>VALUE&#95;SET<br>ORGANIZATION<br>basedata&#95;organization |
| WiNEX-临床路径 | cp&#95;clinical&#95;order&#95;item | TPL&#95;CLINICAL&#95;ORDER&#95;ITEM<br>CLINICAL&#95;SERVICE<br>VALUE&#95;SET<br>ORGANIZATION<br>basedata&#95;organization |
| WiNEX-体检信息 | pe&#95;encounter | PE&#95;ENCOUNTER<br>VALUE&#95;SET<br>EMPLOYEE&#95;INFO<br>PE&#95;PERSON<br>PE&#95;PARAMETER<br>PE&#95;PARAMETER&#95;VALUE<br>ORGANIZATION<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-体检信息 | pe&#95;encounter&#95;order | PE&#95;ORDER<br>PE&#95;PERSON<br>PE&#95;ENCOUNTER<br>basedata&#95;organization |
| WiNEX-体检信息 | pe&#95;encounter&#95;order&#95;item | PE&#95;ORDER&#95;ITEM<br>VALUE&#95;SET<br>PE&#95;ENCOUNTER<br>PE&#95;PERSON<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-体检信息 | pe&#95;report | PE&#95;REPORT<br>PE&#95;PERSON<br>PE&#95;ENCOUNTER<br>basedata&#95;organization |
| WiNEX-体检信息 | pe&#95;result | PE&#95;RESULT<br>PE&#95;PERSON<br>PE&#95;ENCOUNTER<br>basedata&#95;organization |
| WiNEX-体检信息 | crm&#95;pe&#95;record | PE&#95;CUSTOMER&#95;RECORD<br>basedata&#95;organization |
| WiNEX-危急处置 | cv&#95;report | CRITICAL&#95;VALUE&#95;REPORT<br>CRITICAL&#95;VALUE&#95;PROCESS<br>ROLE<br>CV&#95;REPORT&#95;ACTION&#95;LOG<br>VALUE&#95;SET<br>ORGANIZATION<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-危急处置 | cv&#95;detail&#95;lis | LIS&#95;CV&#95;DETAIL<br>VALUE&#95;SET<br>CRITICAL&#95;VALUE&#95;REPORT<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-危急处置 | cv&#95;detail&#95;ris | EXAM&#95;CV&#95;DETAIL<br>VALUE&#95;SET<br>CRITICAL&#95;VALUE&#95;REPORT<br>basedata&#95;organization |
| WiNEX-危急处置 | cv&#95;receipt | CRITICAL&#95;VALUE&#95;RECEIPT<br>basedata&#95;organization |
| WiNEX-危急处置 | cv&#95;notification&#95;object | CV&#95;NOTIFICATION&#95;OBJECT<br>VALUE&#95;SET<br>ORGANIZATION<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-危急处置 | cv&#95;recall | CRITICAL&#95;VALUE&#95;RECALL<br>basedata&#95;organization |
| WiNEX-危急处置 | cv&#95;report&#95;action&#95;log | CV&#95;REPORT&#95;ACTION&#95;LOG<br>VALUE&#95;SET<br>ORGANIZATION<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-基础数据-其他 | dict&#95;unit | sqlTable<br>VALUE&#95;SET<br>basedata&#95;organization |
| WiNEX-基础数据-其他 | dict&#95;dx&#95;mahp | sqlTable<br>CLI&#95;DIAG<br>CLI&#95;DIAG&#95;CODE&#95;SYSTEM<br>CLI&#95;DIAG&#95;SYSTEM&#95;MAPPING<br>basedata&#95;organization |
| WiNEX-基础数据-其他 | dict&#95;surg&#95;operation&#95;mahp | sqlTable<br>SURGERY&#95;CLASSITY&#95;OPERATE<br>basedata&#95;organization |
| WiNEX-基础数据-其他 | dict&#95;frequency | FREQUENCY<br>VALUE&#95;SET<br>basedata&#95;organization |
| WiNEX-基础数据-其他 | dict&#95;med&#95;disp&#95;window | STORAGE&#95;WINDOW<br>STORAGE&#95;WINDOW&#95;SERVICE&#95;TYPE<br>VALUE&#95;SET<br>basedata&#95;organization |
| WiNEX-基础数据-其他 | dict&#95;med&#95;insur | MED&#95;INSTI&#95;MEDICAL&#95;INSURANCE<br>MED&#95;INSUR&#95;CATEGORY<br>VALUE&#95;SET<br>basedata&#95;organization |
| WiNEX-基础数据-其他 | dict&#95;med&#95;insur&#95;category | MED&#95;INSUR&#95;CATEGORY<br>basedata&#95;organization |
| WiNEX-基础数据-其他 | dict&#95;surg&#95;operation | CLINICAL&#95;SERVICE&#95;SURGERY<br>CLINICAL&#95;SERVICE<br>VALUE&#95;SET<br>basedata&#95;organization |
| WiNEX-基础数据-其他 | dict&#95;customer&#95;type | sqlTable |
| WiNEX-基础数据-其他 | service&#95;channel | SERVICE&#95;CHANNEL<br>VALUE&#95;SET |
| WiNEX-基础数据-字典-临床路径 | dict&#95;clin&#95;pathway | CLINICAL&#95;PATHWAY<br>CLINICAL&#95;PATHWAY&#95;ENTRY&#95;RULE<br>VALUE&#95;SET<br>basedata&#95;organization |
| WiNEX-基础数据-字典-临床路径 | dict&#95;cp&#95;disease&#95;x&#95;dx | CLINICAL&#95;PATHWAY&#95;ENTRY&#95;RULE<br>basedata&#95;organization |
| WiNEX-基础数据-字典-位置 | dict&#95;bed | INPATIENT&#95;BED&#95;SERVICE<br>INPATIENT&#95;ROOM<br>ORGANIZATION&#95;CORRELATION<br>VALUE&#95;SET<br>ORGANIZATION<br>basedata&#95;organization |
| WiNEX-基础数据-字典-位置 | dict&#95;clinic&#95;area | CLINIC&#95;AREA<br>VALUE&#95;SET<br>ORGANIZATION<br>basedata&#95;organization |
| WiNEX-基础数据-字典-位置 | dict&#95;clinic&#95;room | CLINIC&#95;ROOM<br>ORGANIZATION<br>CLINIC&#95;AREA<br>basedata&#95;organization |
| WiNEX-基础数据-字典-位置 | dict&#95;inp&#95;room | INPATIENT&#95;ROOM<br>INPATIENT&#95;BED&#95;SERVICE<br>VALUE&#95;SET<br>ORGANIZATION<br>basedata&#95;organization |
| WiNEX-基础数据-字典-医疗服务 | dict&#95;service&#95;item | CLINICAL&#95;SERVICE<br>CHARGING&#95;ITEM<br>BS&#95;SELF<br>basedata&#95;organization |
| WiNEX-基础数据-字典-医疗服务 | dict&#95;service&#95;med | CLINICAL&#95;SERVICE&#95;MEDICATION<br>KNW&#95;RULE&#95;ITEM<br>CLINICAL&#95;SERVICE&#95;DRUG<br>CLINICAL&#95;SERVICE&#95;DRUG&#95;EXT<br>MEDICINE<br>KNW&#95;RULE&#95;DEFAULT&#95;DOSE<br>VALUE&#95;SET<br>basedata&#95;organization |
| WiNEX-基础数据-字典-员工 | dict&#95;medical&#95;team&#95;x&#95;employee | ORGANIZATION<br>ORGANIZATION&#95;X&#95;EMPLOYEE<br>EMPLOYEE&#95;INFO<br>ORGANIZATION&#95;CORRELATION<br>basedata&#95;organization |
| WiNEX-基础数据-字典-员工 | dict&#95;employee&#95;x&#95;dept | ORGANIZATION<br>ORGANIZATION&#95;X&#95;EMPLOYEE<br>EMPLOYEE&#95;INFO<br>VALUE&#95;SET<br>basedata&#95;organization |
| WiNEX-基础数据-字典-员工 | dict&#95;employee | EMPLOYEE&#95;INFO<br>ORGANIZATION&#95;X&#95;EMPLOYEE<br>ORGANIZATION<br>EMPLOYEE&#95;IDCARD<br>EMPLOYEE&#95;TELECOM<br>BUSINESS&#95;UNIT&#95;X&#95;BU&#95;TYPE<br>EMPLOYEE&#95;MEDINS&#95;INFO&#95;CODE<br>MICI&#95;DOCTOR&#95;INFO&#95;SH<br>VALUE&#95;SET<br>basedata&#95;organization |
| WiNEX-基础数据-字典-员工 | dict&#95;employee&#95;x&#95;bill&#95;dept | EMPLOYEE&#95;INFO<br>ORGANIZATION&#95;X&#95;EMPLOYEE<br>ORGANIZATION<br>ORGANIZATION&#95;CORRELATION<br>basedata&#95;organization |
| WiNEX-基础数据-字典-就诊科目服务 | enc&#95;subject&#95;service | sqlTable<br>ENC&#95;SUBJ&#95;SERVICE<br>ORGANIZATION<br>VALUE&#95;SET<br>ESS&#95;RELATED&#95;CATEGORY<br>basedata&#95;organization<br>ESS&#95;CATEGORY |
| WiNEX-基础数据-字典-就诊科目服务 | dict&#95;register&#95;category | ESS&#95;CATEGORY<br>ESS&#95;CATE&#95;RELATED&#95;ENC&#95;TYPE<br>VALUE&#95;SET<br>basedata&#95;organization |
| WiNEX-基础数据-字典-支付方式 | dict&#95;payment&#95;method | MED&#95;INSTI&#95;PAYMENT&#95;METHOD<br>VALUE&#95;SET<br>basedata&#95;organization |
| WiNEX-基础数据-字典-收费项目 | dict&#95;charge&#95;item | CHARGING&#95;ITEM<br>MED&#95;INSTI&#95;CHARGING&#95;ITEM<br>COMMODITY&#95;STATISTICS&#95;SUBJECT<br>CHARGING&#95;ITEM&#95;CATEGORY<br>MED&#95;INSTI&#95;CHARGING&#95;ITEM&#95;PRICE<br>CHARGING&#95;ITEM&#95;PRICE<br>BASIC&#95;DATA&#95;MAPPING<br>MED&#95;INSUR&#95;BASIC&#95;DATA<br>VALUE&#95;SET<br>basedata&#95;organization |
| WiNEX-基础数据-字典-收费项目 | dict&#95;charge&#95;item&#95;category | CHARGING&#95;ITEM&#95;CATEGORY<br>basedata&#95;organization<br>VALUE&#95;SET |
| WiNEX-基础数据-字典-收费项目 | dict&#95;charge&#95;item&#95;group | MED&#95;INISTI&#95;CHARGING&#95;ITEM&#95;GROUP<br>CHARGING&#95;ITEM<br>MED&#95;INSTI&#95;CHARGING&#95;ITEM<br>MED&#95;INSTI&#95;CHARGING&#95;ITEM&#95;PRICE<br>CHARGING&#95;ITEM&#95;PRICE<br>basedata&#95;organization |
| WiNEX-基础数据-字典-时间 | dict&#95;holiday | HOLIDAY<br>VALUE&#95;SET |
| WiNEX-基础数据-字典-组织 | dict&#95;drug&#95;supplier | sqlTable<br>ORGANIZATION<br>ENTERPRISE<br>ORGANIZATION&#95;TELECOM<br>basedata&#95;organization |
| WiNEX-基础数据-字典-组织 | dict&#95;dept | ORGANIZATION<br>ORGANIZATION&#95;CORRELATION<br>BUSINESS&#95;UNIT&#95;X&#95;BU&#95;TYPE<br>ORGANIZATION&#95;X&#95;ENCOUNTER&#95;TYPE<br>BASIC&#95;DATA&#95;MAPPING<br>MED&#95;INSUR&#95;BASIC&#95;DATA<br>VALUE&#95;SET<br>basedata&#95;organization<br>sqlTable |
| WiNEX-基础数据-字典-组织 | dict&#95;ward | ORGANIZATION<br>ORGANIZATION&#95;CORRELATION<br>BUSINESS&#95;UNIT&#95;X&#95;BU&#95;TYPE<br>VALUE&#95;SET<br>basedata&#95;organization |
| WiNEX-基础数据-字典-组织 | dict&#95;dept&#95;x&#95;ward | ORGANIZATION<br>BUSINESS&#95;UNIT&#95;CORRELATION<br>ORGANIZATION&#95;CORRELATION<br>basedata&#95;organization |
| WiNEX-基础数据-字典-组织 | dict&#95;pharmacy | DRUG&#95;STORAGE<br>ORGANIZATION<br>PHARMACY<br>ORGANIZATION&#95;X&#95;ENCOUNTER&#95;TYPE<br>basedata&#95;organization<br>VALUE&#95;SET |
| WiNEX-基础数据-字典-组织 | dict&#95;storage&#95;drug | DRUG&#95;STORAGE<br>ORGANIZATION<br>ORGANIZATION&#95;X&#95;ENCOUNTER&#95;TYPE<br>basedata&#95;organization |
| WiNEX-基础数据-字典-组织 | dict&#95;storage&#95;subs | SUBSTANCE&#95;STORAGE<br>ORGANIZATION<br>basedata&#95;organization<br>VALUE&#95;SET |
| WiNEX-基础数据-字典-组织 | dict&#95;drug&#95;manufacturer | ORGANIZATION<br>ORGANIZATION&#95;CORRELATION<br>basedata&#95;organization |
| WiNEX-基础数据-字典-组织 | dict&#95;medical&#95;team | ORGANIZATION<br>MEDICAL&#95;TEAM<br>ORGANIZATION&#95;X&#95;EMPLOYEE<br>EMPLOYEE&#95;INFO<br>ORGANIZATION&#95;CORRELATION<br>basedata&#95;organization |
| WiNEX-基础数据-字典-药品商品 | dict&#95;medicine&#95;inp&#95;route | sqlTable<br>VALUE&#95;SET<br>CODE&#95;SYSTEM<br>basedata&#95;organization |
| WiNEX-基础数据-字典-药品商品 | dict&#95;medicine&#95;outp&#95;route | sqlTable<br>VALUE&#95;SET<br>CODE&#95;SYSTEM<br>basedata&#95;organization |
| WiNEX-基础数据-字典-药品商品 | dict&#95;medicine&#95;dosage&#95;form | sqlTable<br>VALUE&#95;SET<br>basedata&#95;organization |
| WiNEX-基础数据-字典-药品商品 | dict&#95;medicine&#95;pharm | sqlTable<br>VALUE&#95;SET<br>basedata&#95;organization |
| WiNEX-基础数据-字典-药品商品 | dict&#95;medicine | MEDICINE<br>CLINICAL&#95;SERVICE&#95;MEDICATION<br>MEDICINE&#95;DETAIL<br>CLINICAL&#95;SERVICE&#95;DRUG<br>CLINICAL&#95;SERVICE&#95;DRUG&#95;EXT<br>MEDICINE&#95;HOSPITAL&#95;SETTINGS<br>MEDICATION&#95;DOSAGE&#95;ROUTE<br>CLINICAL&#95;SERVICE<br>BASIC&#95;DATA&#95;MAPPING<br>MED&#95;INSUR&#95;BASIC&#95;DATA<br>VALUE&#95;SET<br>ORGANIZATION<br>basedata&#95;organization |
| WiNEX-基础数据-字典-药品商品 | dict&#95;medicine&#95;ext | MEDICINE<br>MEDICINE&#95;DETAIL<br>MEDICINE&#95;HOSPITAL&#95;SETTINGS<br>MEDICINE&#95;REGION&#95;SETTINGS<br>MEDICINE&#95;EXTENDED&#95;ATTRIBUTE<br>basedata&#95;organization |
| WiNEX-基础数据-字典-药品商品 | dict&#95;medicine&#95;price | MEDICINE&#95;PRICE<br>MEDICINE<br>VALUE&#95;SET<br>basedata&#95;organization |
| WiNEX-基础数据-字典-药品商品 | dict&#95;medicine&#95;pack&#95;unit | MEDICINE&#95;PACKING&#95;UNIT<br>MEDICINE<br>VALUE&#95;SET<br>basedata&#95;organization |
| WiNEX-基础数据-字典-药品商品 | dict&#95;medicine&#95;insurance | MEDICINE<br>SELF&#95;AFFORDING&#95;RATIO<br>BASIC&#95;DATA&#95;MAPPING<br>MED&#95;INSUR&#95;BASIC&#95;DATA<br>MED&#95;INSTI&#95;INSUR&#95;CLASS<br>MEDICINE&#95;HOSPITAL&#95;SETTINGS<br>basedata&#95;organization |
| WiNEX-基础数据-字典-药品商品 | dict&#95;medicine&#95;attr&#95;ext | MEDICINE<br>CLINICAL&#95;SERVICE&#95;MEDICATION<br>VALUE&#95;SET<br>basedata&#95;organization |
| WiNEX-基础数据-字典-药品商品 | dict&#95;medicine&#95;neg&#95;expire | MED&#95;NEGOTIATION&#95;EXPIRY&#95;DATE<br>MEDICINE<br>basedata&#95;organization |
| WiNEX-基础数据-字典-诊断 | dict&#95;dx | sqlTable<br>CLI&#95;DIAG<br>BASIC&#95;DATA&#95;MAPPING<br>MED&#95;INSUR&#95;BASIC&#95;DATA<br>CLI&#95;DIAG&#95;CODE&#95;SYSTEM<br>CLI&#95;DIAG&#95;SYSTEM&#95;MAPPING<br>CLI&#95;DIAG&#95;MAPPING<br>DIAG&#95;CODE&#95;SYSTEM&#95;WHITE&#95;LIST<br>basedata&#95;organization |
| WiNEX-基础数据-术语 | ref&#95;admin&#95;division | sqlTable<br>ADMINISTRATIVE&#95;DIVISION<br>basedata&#95;organization |
| WiNEX-基础数据-术语 | value&#95;set | VALUE&#95;SET |
| WiNEX-基础数据-电子病历字典 | emr&#95;dict&#95;class | EMR&#95;CLASS<br>basedata&#95;organization |
| WiNEX-基础数据-诊断字典映射 | cli&#95;diag&#95;system&#95;mapping | CLI&#95;DIAG&#95;SYSTEM&#95;MAPPING<br>VALUE&#95;SET<br>basedata&#95;organization |
| WiNEX-基础数据-诊断字典映射 | cli&#95;diag&#95;mapping | CLI&#95;DIAG&#95;MAPPING<br>basedata&#95;organization |
| WiNEX-住院医嘱(新) | inp&#95;clinic&#95;order&#95;item | INP&#95;CLI&#95;ORDER&#95;ITEM<br>INP&#95;CLI&#95;ORDER<br>INPATIENT&#95;ENCOUNTER<br>CLINICAL&#95;SERVICE<br>INP&#95;CLI&#95;ORDER&#95;EXT<br>INP&#95;CLI&#95;ORDER&#95;ITEM&#95;EXT<br>INP&#95;CLINCAL&#95;GCP&#95;INFO<br>VALUE&#95;SET<br>ORGANIZATION<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-住院医嘱(新) | inp&#95;clinic&#95;order&#95;item&#95;herb | INP&#95;CLI&#95;ORDER&#95;ITEM<br>INP&#95;CLI&#95;ORDER<br>INPATIENT&#95;ENCOUNTER<br>VALUE&#95;SET<br>ORGANIZATION<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-住院医嘱(新) | inp&#95;clinic&#95;order&#95;item&#95;drug | INP&#95;CLI&#95;ORDER&#95;ITEM<br>INP&#95;CLI&#95;ORDER<br>INPATIENT&#95;ENCOUNTER<br>VALUE&#95;SET<br>ORGANIZATION<br>CLINICAL&#95;SERVICE&#95;MEDICATION<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-住院医嘱(新) | inp&#95;clinic&#95;order&#95;item&#95;adt | INP&#95;CLI&#95;ORDER&#95;ITEM<br>INP&#95;CLI&#95;ORDER<br>INPATIENT&#95;ENCOUNTER<br>VALUE&#95;SET<br>ORGANIZATION<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-住院医嘱(新) | inp&#95;clinic&#95;order&#95;item&#95;antibact | INP&#95;CLI&#95;ORDER&#95;ITEM<br>INP&#95;CLI&#95;ORDER<br>INPATIENT&#95;ENCOUNTER<br>VALUE&#95;SET<br>ORGANIZATION<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-住院医嘱(新) | inp&#95;clinic&#95;order&#95;item&#95;patr | INP&#95;PSYCHOTROPICS&#95;REC&#95;INFO<br>INP&#95;CLI&#95;ORDER<br>INP&#95;CLI&#95;ORDER&#95;ITEM<br>INPATIENT&#95;ENCOUNTER<br>VALUE&#95;SET<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-住院发药 | inp&#95;med&#95;disp&#95;detail | INP&#95;MED&#95;DISPENSE&#95;DETAIL<br>MEDICINE<br>CLINICAL&#95;SERVICE&#95;MEDICATION<br>VALUE&#95;SET<br>INPATIENT&#95;ENCOUNTER<br>INP&#95;MEDICATION&#95;DISPENSE<br>INP&#95;MED&#95;DISPENSE&#95;PLAN<br>INP&#95;MED&#95;DISP&#95;REQ&#95;ORDER&#95;ITEM<br>ORGANIZATION<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization<br>value&#95;mapping<br>INP&#95;MED&#95;RETURN&#95;DETAIL<br>INP&#95;MEDICATION&#95;RETURN |
| WiNEX-药品采购 | med&#95;purch&#95;stock&#95;bill | MED&#95;PURCHASE&#95;STOCK&#95;IN&#95;BILL<br>VALUE&#95;SET<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-药品采购 | med&#95;purch&#95;stock&#95;bill&#95;dtl | MED&#95;PURCHASE&#95;STOCK&#95;BILL&#95;DETAIL<br>MEDICINE<br>ORGANIZATION<br>VALUE&#95;SET<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-门诊医嘱 | outp&#95;clinic&#95;order | CLINICAL&#95;ORDER<br>OUTPATIENT&#95;ENCOUNTER<br>HERB&#95;ORDER<br>DRUG&#95;ORDER<br>VALUE&#95;SET<br>ORGANIZATION<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-门诊医嘱 | outp&#95;clinic&#95;order&#95;item | CLINICAL&#95;ORDER&#95;ITEM<br>CLINICAL&#95;SERVICE<br>VALUE&#95;SET<br>SERVICE&#95;REQUISITION<br>HERB&#95;RECIPE<br>DRUG&#95;ORDER&#95;ITEM<br>DRUG&#95;RECIPE<br>CLINIC&#95;ORDER&#95;ORDER&#95;DETAIL<br>SERVICE&#95;PURCH&#95;ORDER&#95;DETAIL<br>CLINICAL&#95;ORDER<br>OUTPATIENT&#95;ENCOUNTER<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-门诊医嘱 | outp&#95;clinic&#95;order&#95;item&#95;herb | HERB&#95;ORDER&#95;ITEM<br>CLINICAL&#95;ORDER&#95;ITEM<br>MEDICINE<br>HERB&#95;RECIPE<br>CLINICAL&#95;ORDER<br>OUTPATIENT&#95;ENCOUNTER<br>VALUE&#95;SET<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-门诊医嘱 | outp&#95;clinic&#95;order&#95;item&#95;drug | DRUG&#95;ORDER&#95;ITEM<br>CLINICAL&#95;ORDER&#95;ITEM<br>MEDICINE<br>VALUE&#95;SET<br>DRUG&#95;ORDER<br>CLINICAL&#95;ORDER<br>OUTPATIENT&#95;ENCOUNTER<br>DRUG&#95;RECIPE<br>ORGANIZATION<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-门诊医嘱 | outp&#95;clinic&#95;order&#95;item&#95;anti | CLINICAL&#95;ORDER&#95;ITEM<br>CLINICAL&#95;SERVICE&#95;DRUG<br>CLINICAL&#95;ORDER<br>OUTPATIENT&#95;ENCOUNTER<br>basedata&#95;organization |
| WiNEX-门诊医嘱 | outp&#95;clinic&#95;order&#95;item&#95;patr | PSYCHOTROPICS&#95;RECEIVER&#95;INFO<br>CLINICAL&#95;ORDER&#95;ITEM<br>VALUE&#95;SET<br>CLINICAL&#95;ORDER<br>OUTPATIENT&#95;ENCOUNTER<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-门诊发药 | outp&#95;med&#95;disp&#95;detail | OUTP&#95;MED&#95;DISPENSE&#95;DETAIL<br>MEDICINE<br>CLINICAL&#95;SERVICE&#95;MEDICATION<br>OUTPATIENT&#95;ENCOUNTER<br>OUTP&#95;MEDICATION&#95;DISPENSE<br>MED&#95;DISPENSE&#95;REQ&#95;ORDER&#95;ITEM<br>SERVICE&#95;PURCH&#95;ORDER&#95;DETAIL&#95;EXT<br>VALUE&#95;SET<br>ORGANIZATION<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization<br>value&#95;mapping<br>OUTP&#95;MED&#95;RETURN&#95;DETAIL<br>OUTP&#95;MEDICATION&#95;RETURN |
| WiNEX-孕产建卡 | mh&#95;pregnancy&#95;document | PREGNANCY&#95;DOCUMENT<br>OUTPATIENT&#95;PREGNANCY&#95;ENCOUNTER<br>OUTPATIENT&#95;RECORD<br>PREGNANT&#95;PERSON<br>VALUE&#95;SET<br>ORGANIZATION<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization |
| WiNEX-孕产建卡 | mh&#95;outp&#95;followup | PREGNANCY&#95;FOLLOWUP&#95;RECORD<br>EMPLOYEE&#95;INFO<br>VALUE&#95;SET<br>basedata&#95;organization |
| WiNEX-孕妇产检 | mh&#95;prenatal&#95;care&#95;record | OUTPATIENT&#95;PREGNANCY&#95;ENCOUNTER<br>PREGNANCY&#95;DOCUMENT<br>CIS&#95;OUTPATIENT&#95;ENCOUNTER<br>PERSON<br>PERSONAL&#95;ADDRESS<br>PERSONAL&#95;IDENTIFICATION<br>PREG&#95;DOC&#95;SUPPLEMENTARY&#95;INFO<br>FAMILY&#95;MEMBER<br>PERSONAL&#95;TELECOM<br>OUTPATIENT&#95;ENCOUNTER<br>OBS&#95;EMR<br>OBS&#95;EMR&#95;REVIEW&#95;DIAG&#95;DETAIL<br>VALUE&#95;SET<br>EMPLOYEE&#95;INFO<br>value&#95;mapping |
| WiNEX-孕妇产检 | mh&#95;prenatal&#95;past&#95;hx | OUTPATIENT&#95;PREGNANCY&#95;ENCOUNTER<br>PREGNANCY&#95;DOCUMENT<br>CIS&#95;OUTPATIENT&#95;ENCOUNTER<br>PERSON<br>PERSONAL&#95;PREGNANT&#95;HISTORY<br>PERSONAL&#95;DISEASE&#95;HISTORY<br>PREGNANT&#95;HISTORY&#95;DETAIL<br>OBS&#95;EMR<br>OBS&#95;EMR&#95;FIRST&#95;DIAG&#95;DETAIL<br>OBS&#95;EMR&#95;REVIEW&#95;DIAG&#95;DETAIL |
| WiNEX-孕妇产检 | mh&#95;prenatal&#95;surgery&#95;hx | PERSONAL&#95;SURGERY&#95;HISTORY<br>PERSON<br>CIS&#95;OUTPATIENT&#95;ENCOUNTER<br>OUTPATIENT&#95;PREGNANCY&#95;ENCOUNTER<br>PREGNANCY&#95;DOCUMENT |
| WiNEX-孕妇产检 | mh&#95;outp&#95;exam&#95;record | OUTPATIENT&#95;PREGNANCY&#95;ENCOUNTER<br>PREGNANCY&#95;DOCUMENT<br>CIS&#95;OUTPATIENT&#95;ENCOUNTER<br>OBS&#95;EMR<br>OBS&#95;EMR&#95;FIRST&#95;DIAG&#95;DETAIL<br>OBS&#95;FIRST&#95;EXAM<br>OBS&#95;EMR&#95;REVIEW&#95;DIAG&#95;DETAIL<br>OBS&#95;FIRST&#95;DIAGNOSE&#95;GUIDANC<br>OBS&#95;FIRST&#95;PHY&#95;EXAM<br>OBS&#95;REVIEW&#95;PHY&#95;EXAM<br>OBS&#95;REVIEW&#95;EXAM<br>PRE&#95;PREGNCY&#95;HEALTH&#95;ASSESSMENT<br>PREGNANCY&#95;FETAL&#95;CHECK<br>OUTPATIENT&#95;ENCOUNTER<br>VALUE&#95;SET<br>EMPLOYEE&#95;INFO |
| WiNEX-产科就诊 | inp&#95;obs&#95;mat&#95;enc | INPAT&#95;ENCOUNTER&#95;MATERNITY<br>INPATIENT&#95;ENCOUNTER<br>ORGANIZATION&#95;CORRELATION<br>basedata&#95;organization |
| WiNEX-产科就诊 | INP&#95;OBS&#95;NB&#95;ENC | INPATIENT&#95;ENCOUNTER<br>INPAT&#95;ENCOUNTER&#95;NEWBORN<br>ORGANIZATION&#95;CORRELATION<br>VALUE&#95;SET<br>EMPLOYEE&#95;INFO<br>value&#95;mapping<br>basedata&#95;organization |
| WiNEX-产科就诊 | inp&#95;obs&#95;nb&#95;death | NEWBORN&#95;DEATH&#95;REGISTER<br>INPATIENT&#95;ENCOUNTER<br>ORGANIZATION&#95;CORRELATION<br>VALUE&#95;SET<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-产科就诊 | inp&#95;obs&#95;nb&#95;apgar | NEWBORN&#95;APGAR<br>INPATIENT&#95;ENCOUNTER<br>ORGANIZATION&#95;CORRELATION<br>VALUE&#95;SET<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-产科就诊 | inp&#95;obs&#95;mat&#95;dlvr | INPAT&#95;OBS&#95;DELIVERY<br>INPATIENT&#95;ENCOUNTER<br>ORGANIZATION&#95;CORRELATION<br>VALUE&#95;SET<br>EMPLOYEE&#95;INFO<br>value&#95;mapping<br>basedata&#95;organization |
| WiNEX-产科就诊 | inp&#95;obs&#95;mat&#95;dlvr&#95;dtl | INPAT&#95;OBS&#95;DLVR&#95;DETAIL<br>INPATIENT&#95;ENCOUNTER<br>ORGANIZATION&#95;CORRELATION<br>INPAT&#95;OBS&#95;DELIVERY<br>VALUE&#95;SET<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-产科就诊 | inp&#95;obs&#95;mat&#95;dlvr&#95;fetus | INPAT&#95;OBS&#95;DLVR&#95;FETUS<br>INPATIENT&#95;ENCOUNTER<br>ORGANIZATION&#95;CORRELATION<br>basedata&#95;organization |
| WiNEX-产科就诊 | inp&#95;obs&#95;case&#95;death | MATERNAL&#95;DEATH&#95;RECORD<br>INPATIENT&#95;ENCOUNTER<br>ORGANIZATION&#95;CORRELATION<br>VALUE&#95;SET<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-会诊信息 | consult&#95;apply | INPATIENT&#95;CONSULT&#95;APPLY<br>INPATIENT&#95;ENCOUNTER<br>INPATIENT&#95;BED&#95;SERVICE<br>ORGANIZATION&#95;CORRELATION<br>VALUE&#95;SET<br>EMPLOYEE&#95;INFO<br>ORGANIZATION<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-会诊信息 | consult&#95;invitation | INP&#95;CONSULT&#95;INVITATION<br>ORGANIZATION<br>EMPLOYEE&#95;INFO<br>INPATIENT&#95;CONSULT&#95;APPLY<br>INPATIENT&#95;ENCOUNTER<br>ORGANIZATION&#95;CORRELATION<br>basedata&#95;organization |
| WiNEX-会诊信息 | consult&#95;reply | INPATIENT&#95;CONSULT&#95;REPLY<br>ORGANIZATION<br>VALUE&#95;SET<br>EMPLOYEE&#95;INFO<br>INPATIENT&#95;CONSULT&#95;APPLY<br>INPATIENT&#95;ENCOUNTER<br>ORGANIZATION&#95;CORRELATION<br>basedata&#95;organization |
| WiNEX-住院就诊 | inp&#95;encounter | INPATIENT&#95;ENCOUNTER<br>INPATIENT&#95;RECORD<br>VALUE&#95;SET<br>EMPLOYEE&#95;INFO<br>ORGANIZATION<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-住院就诊 | inp&#95;insurance | INPATIENT&#95;INSURANCE<br>VALUE&#95;SET<br>INPATIENT&#95;ENCOUNTER<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-住院就诊 | inp&#95;register | INPAT&#95;REGISTER<br>INPATIENT&#95;ENCOUNTER<br>INPATIENT&#95;ROOM<br>INPATIENT&#95;BED&#95;SERVICE<br>EMPLOYEE&#95;INFO<br>VALUE&#95;SET<br>ORGANIZATION<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-住院就诊 | inp&#95;discharge | INPAT&#95;DISCHARGE<br>INPATIENT&#95;ENCOUNTER<br>VALUE&#95;SET<br>EMPLOYEE&#95;INFO<br>ORGANIZATION<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-住院就诊 | inp&#95;participant | INPATIENT&#95;PARTICIPANT<br>INPATIENT&#95;ENCOUNTER<br>VALUE&#95;SET<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-住院就诊 | inp&#95;bed | INPAT&#95;BED&#95;IN&#95;USE<br>INPATIENT&#95;ROOM<br>INPATIENT&#95;BED&#95;SERVICE<br>INPATIENT&#95;ENCOUNTER<br>VALUE&#95;SET<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-住院就诊 | inp&#95;nursing | INP&#95;CLI&#95;ORDER&#95;ITEM<br>VALUE&#95;SET<br>INP&#95;CLI&#95;ORDER<br>INPATIENT&#95;ENCOUNTER<br>basedata&#95;organization<br>value&#95;mapping<br>CLINICAL&#95;SERVICE |
| WiNEX-住院就诊 | inp&#95;adm | INPAT&#95;ADMITTED<br>VALUE&#95;SET<br>EMPLOYEE&#95;INFO<br>INPATIENT&#95;ENCOUNTER<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-住院就诊 | inp&#95;medical&#95;team | INPATIENT&#95;MEDICAL&#95;TEAM<br>INPATIENT&#95;ENCOUNTER<br>EMPLOYEE&#95;INFO<br>ORGANIZATION<br>VALUE&#95;SET<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-住院就诊 | inp&#95;appointment | INPAT&#95;APPOINTMENT<br>INPATIENT&#95;ROOM<br>INPATIENT&#95;BED&#95;SERVICE<br>INPATIENT&#95;ENCOUNTER<br>VALUE&#95;SET<br>ORGANIZATION<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-住院就诊 | inp&#95;transfer | INPAT&#95;TRANSFER<br>INPATIENT&#95;ENCOUNTER<br>VALUE&#95;SET<br>EMPLOYEE&#95;INFO<br>ORGANIZATION<br>INPATIENT&#95;BED&#95;SERVICE<br>INPAT&#95;TRANSFER&#95;PARTICIPANT<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-住院就诊 | inp&#95;contact | INPATIENT&#95;CONTACT<br>INPATIENT&#95;ENCOUNTER<br>VALUE&#95;SET<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-住院就诊 | inp&#95;record | INPATIENT&#95;RECORD<br>INPATIENT&#95;ENCOUNTER<br>VALUE&#95;SET<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-住院就诊 | inp&#95;adm&#95;notice | INPAT&#95;ADMISSION&#95;CERTIFICATE<br>INPAT&#95;REGISTER<br>OUTPAT&#95;CERTIFICATE<br>OUTPATIENT&#95;ENCOUNTER<br>VALUE&#95;SET<br>ORGANIZATION<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-住院就诊 | inp&#95;certificate | INPAT&#95;CERTIFICATE<br>INPAT&#95;CERTIFICATE&#95;ATTRIBUTE<br>INPATIENT&#95;BED&#95;SERVICE<br>VALUE&#95;SET<br>ORGANIZATION<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-住院就诊 | crm&#95;inp&#95;record | INPAT&#95;ENCOUNTER&#95;CUSTOMER<br>basedata&#95;organization<br>VALUE&#95;SET<br>ORGANIZATION<br>value&#95;mapping |
| WiNEX-住院就诊 | inp&#95;dept&#95;trace | INPAT&#95;DEPT&#95;TRACE<br>INPATIENT&#95;ENCOUNTER<br>basedata&#95;organization<br>VALUE&#95;SET<br>ORGANIZATION<br>value&#95;mapping |
| WiNEX-住院就诊 | inp&#95;bed&#95;trace | INPAT&#95;BED&#95;TRACE<br>INPATIENT&#95;ENCOUNTER<br>INPATIENT&#95;ROOM<br>INPATIENT&#95;BED&#95;SERVICE<br>VALUE&#95;SET<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization<br>ORGANIZATION |
| WiNEX-住院就诊 | inp&#95;encounter&#95;status | INPAT&#95;ENCOUNTER&#95;STATUS<br>INPATIENT&#95;ENCOUNTER<br>basedata&#95;organization<br>VALUE&#95;SET<br>EMPLOYEE&#95;INFO<br>ORGANIZATION |
| WiNEX-住院诊断 | inp&#95;dx | INP&#95;PATIENT&#95;ENC&#95;DIAGNOSIS<br>INPATIENT&#95;ENCOUNTER<br>INP&#95;TCM&#95;DIAGNOSIS&#95;INFO<br>ORGANIZATION&#95;CORRELATION<br>VALUE&#95;SET<br>EMPLOYEE&#95;INFO<br>ORGANIZATION<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-住院诊断 | inp&#95;dx&#95;tcm | INP&#95;TCM&#95;DIAGNOSIS&#95;INFO<br>INPATIENT&#95;ENCOUNTER<br>VALUE&#95;SET<br>INP&#95;PATIENT&#95;ENC&#95;DIAGNOSIS<br>ORGANIZATION&#95;CORRELATION<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-住院诊断 | inp&#95;dx&#95;tcm&#95;relationship | INP&#95;TCM&#95;DIAGNOSIS&#95;ASSOCIATE<br>INP&#95;PATIENT&#95;ENC&#95;DIAGNOSIS<br>INPATIENT&#95;ENCOUNTER<br>ORGANIZATION&#95;CORRELATION<br>basedata&#95;organization |
| WiNEX-分诊候诊 | outp&#95;triage | TRIAGE<br>OUTPATIENT&#95;ENCOUNTER<br>EMPLOYEE&#95;INFO<br>CLINIC&#95;ROOM<br>CLINIC&#95;DESK<br>OUTPATIENT&#95;RECORD<br>OUTP&#95;SCHEDULE<br>VALUE&#95;SET<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-分诊候诊 | outp&#95;triage&#95;call&#95;action | CALL&#95;ACTION<br>VALUE&#95;SET<br>TRIAGE<br>OUTPATIENT&#95;ENCOUNTER<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-分诊候诊 | outp&#95;triage&#95;action | TRIAGE&#95;ACTION<br>VALUE&#95;SET<br>CLINIC&#95;AREA<br>CLINIC&#95;ROOM<br>CLINIC&#95;DESK<br>TRIAGE<br>OUTPATIENT&#95;ENCOUNTER<br>EMPLOYEE&#95;INFO<br>ORGANIZATION<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-分诊候诊 | triage&#95;waitlist | WAITLIST<br>VALUE&#95;SET<br>CLINIC&#95;AREA<br>EMPLOYEE&#95;INFO<br>ORGANIZATION<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-分诊候诊 | triage&#95;waitlist&#95;scope | WAITLIST&#95;TRIAGE&#95;SCOPE<br>ENC&#95;SUBJ&#95;SERVICE<br>VALUE&#95;SET<br>basedata&#95;organization |
| WiNEX-分诊候诊 | triage&#95;role&#95;queue | ROLE&#95;WAITING&#95;INFORMATION<br>VALUE&#95;SET<br>ROLE&#95;WAITING&#95;INFORMATION&#95;ES<br>CLINIC&#95;AREA<br>CLINIC&#95;ROOM<br>CLINIC&#95;DESK<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization<br>value&#95;mapping<br>ORGANIZATION |
| WiNEX-分诊候诊 | triage&#95;role&#95;queue&#95;action | ROLE&#95;WAITING&#95;ACTION<br>VALUE&#95;SET<br>CLINIC&#95;ROOM<br>CLINIC&#95;DESK<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-排班号源 | outp&#95;schedule&#95;time&#95;segment | OUTP&#95;SCHEDULE&#95;TIME&#95;SEGMENT<br>basedata&#95;organization |
| WiNEX-排班号源 | outp&#95;number&#95;pool | OUTP&#95;NUMBER&#95;POOL<br>ESS&#95;CATEGORY<br>ENC&#95;SUBJ&#95;SERVICE<br>OUTP&#95;ENC&#95;CHARGE&#95;SERVICE<br>VALUE&#95;SET<br>ORGANIZATION<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-排班号源 | outp&#95;number | OUTP&#95;NUMBER<br>basedata&#95;organization |
| WiNEX-排班号源 | outp&#95;substitute | OUTP&#95;SUBSTITUTE<br>ENC&#95;SUBJ&#95;SERVICE<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization |
| WiNEX-排班号源 | outp&#95;schedule | OUTP&#95;SCHEDULE<br>ESS&#95;CATEGORY<br>ENC&#95;SUBJ&#95;SERVICE<br>ORGANIZATION<br>VALUE&#95;SET<br>OUTP&#95;ENC&#95;CHARGE&#95;SERVICE<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-排班号源 | outp&#95;schedule&#95;doctor | OUTP&#95;DOCTOR&#95;SCHEDULE<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization |
| WiNEX-门诊就诊 | outp&#95;encounter | OUTPATIENT&#95;ENCOUNTER<br>OUTPATIENT&#95;RECORD<br>EMPLOYEE&#95;INFO<br>ORGANIZATION<br>ENC&#95;SUBJ&#95;SERVICE<br>RESEARCH&#95;PROJECT<br>VALUE&#95;SET<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-门诊就诊 | outp&#95;insurance | INSURANCE<br>VALUE&#95;SET<br>OUTPATIENT&#95;ENCOUNTER<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-门诊就诊 | outp&#95;register | REGISTER<br>EMPLOYEE&#95;INFO<br>ESS&#95;CATEGORY<br>OUTPATIENT&#95;ENCOUNTER<br>APPOINTMENT<br>VALUE&#95;SET<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-门诊就诊 | outp&#95;appointment | APPOINTMENT<br>ESS&#95;CATEGORY<br>OUTPATIENT&#95;ENCOUNTER<br>VALUE&#95;SET<br>EMPLOYEE&#95;INFO<br>ORGANIZATION<br>basedata&#95;organization<br>value&#95;mapping<br>OUTP&#95;APPOINTMENT&#95;BREAK |
| WiNEX-门诊就诊 | outp&#95;record | OUTPATIENT&#95;RECORD<br>OUTPATIENT&#95;ENCOUNTER<br>VALUE&#95;SET<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-门诊就诊 | outp&#95;contact | OUTPATIENT&#95;CONTACT<br>OUTPATIENT&#95;ENCOUNTER<br>VALUE&#95;SET<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-门诊就诊 | outp&#95;certificate | OUTPAT&#95;CERTIFICATE<br>VALUE&#95;SET<br>SICK&#95;LEAVE&#95;CERTIFICATE<br>CERTIFICATE&#95;DIAGNOSTIC<br>OUTPATIENT&#95;ENCOUNTER<br>ORGANIZATION<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-门诊就诊 | crm&#95;outp&#95;record | ENCOUNTER&#95;PREMIUM&#95;CUSTOMER<br>VALUE&#95;SET<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-门诊就诊 | outp&#95;doctor&#95;reception | DOCTOR&#95;RECEPTION<br>VALUE&#95;SET<br>ORGANIZATION<br>basedata&#95;organization |
| WiNEX-门诊诊断 | outp&#95;dx&#95;principal | DIAGNOSIS&#95;PRINCIPAL<br>DIAGNOSIS&#95;ENCOUNTER<br>OUTPATIENT&#95;ENCOUNTER<br>ORGANIZATION&#95;CORRELATION<br>ORGANIZATION<br>EMPLOYEE&#95;INFO<br>VALUE&#95;SET<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-患者信息 | person | PERSON<br>PERSON&#95;AGGREGATE<br>VALUE&#95;SET<br>value&#95;mapping<br>basedata&#95;organization |
| WiNEX-患者信息 | person&#95;address | PERSONAL&#95;ADDRESS<br>VALUE&#95;SET<br>value&#95;mapping<br>basedata&#95;organization |
| WiNEX-患者信息 | person&#95;contact | VALUE&#95;SET<br>PERSONAL&#95;TELECOM<br>BIZ&#95;ROLE&#95;CONTACT<br>ROLE<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-患者信息 | person&#95;identification | PERSONAL&#95;IDENTIFICATION<br>VALUE&#95;SET<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-患者信息 | person&#95;identity | PERSONAL&#95;IDENTITY<br>VALUE&#95;SET<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-患者健康体征 | person&#95;health&#95;condition | ENCOUNTER&#95;HEALTH&#95;STATUS<br>OUTPATIENT&#95;ENCOUNTER<br>VALUE&#95;SET<br>basedata&#95;organization<br>value&#95;mapping<br>INPAT&#95;HEALTH&#95;CONDITION<br>INPATIENT&#95;ENCOUNTER |
| WiNEX-患者健康史 | person&#95;allergy&#95;hx | PERSONAL&#95;ALLERGY&#95;HISTORY<br>VALUE&#95;SET<br>MEDICINE&#95;ALLERGY&#95;HISTORY<br>NON&#95;MEDICINE&#95;ALLERGY&#95;HISTORY<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-患者健康史 | person&#95;med&#95;allergy&#95;test&#95;hx | MEDICINE&#95;ALLERGY&#95;TEST&#95;HISTORY<br>VALUE&#95;SET<br>EMPLOYEE&#95;INFO<br>ORGANIZATION<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-手术麻醉安排 | surg&#95;schedule | INP&#95;SURGICAL&#95;PLAN<br>INPATIENT&#95;ENCOUNTER<br>EMPLOYEE&#95;INFO<br>ORGANIZATION<br>VALUE&#95;SET<br>INP&#95;CLINICAL&#95;ORDER&#95;ITEM<br>ORGANIZATION&#95;CORRELATION<br>basedata&#95;organization |
| WiNEX-手术麻醉安排 | surg&#95;anes&#95;schedule | INP&#95;SURGICAL&#95;ANESTHESIA&#95;PLAN<br>CLINICAL&#95;SERVICE<br>INP&#95;SURGICAL&#95;PLAN<br>ORGANIZATION&#95;CORRELATION<br>VALUE&#95;SET<br>basedata&#95;organization<br>INPATIENT&#95;ENCOUNTER |
| WiNEX-手术麻醉安排 | surg&#95;operator&#95;schedule | INP&#95;SURGICAL&#95;OPERATOR&#95;PLAN<br>INP&#95;SURGICAL&#95;PLAN<br>ORGANIZATION&#95;CORRELATION<br>VALUE&#95;SET<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization<br>INPATIENT&#95;ENCOUNTER |
| WiNEX-手术麻醉安排 | surg&#95;statistic | INP&#95;SURGICAL&#95;PLAN<br>PERSON<br>ORGANIZATION&#95;CORRELATION<br>EMPLOYEE&#95;INFO<br>VALUE&#95;SET<br>ORGANIZATION<br>basedata&#95;organization |
| WiNEX-护理健康教育文书 | chart&#95;main | NHE&#95;ARCHIVE<br>INPATIENT&#95;ENCOUNTER<br>ORGANIZATION<br>EMPLOYEE&#95;INFO<br>VALUE&#95;SET<br>basedata&#95;organization |
| WiNEX-护理文书 | chart&#95;item&#95;value | CHART&#95;ITEM&#95;VALUE<br>INPATIENT&#95;ENCOUNTER<br>NIS&#95;CHART&#95;ITEM<br>NIS&#95;CHART&#95;LIST<br>CHART&#95;MAIN<br>VALUE&#95;SET<br>basedata&#95;organization |
| WiNEX-护理文书 | chart&#95;item&#95;value&#95;vital&#95;sign | CHART&#95;ITEM&#95;VALUE<br>INPATIENT&#95;ENCOUNTER<br>CHART&#95;MAIN<br>VALUE&#95;SET<br>basedata&#95;organization |
| WiNEX-护理文书 | chart&#95;main | CHART&#95;MAIN<br>INPATIENT&#95;ENCOUNTER<br>CHART&#95;MAIN&#95;CLASS<br>NIS&#95;CHART&#95;BASE&#95;TEMPLATE<br>VALUE&#95;SET<br>ORGANIZATION<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization |
| WiNEX-移动护理 | nis&#95;mobile&#95;exec | NIS&#95;MOBILE&#95;EXE<br>INPATIENT&#95;ENCOUNTER<br>EXEC&#95;PLAN<br>NIS&#95;MOBILE&#95;EXE&#95;EXT<br>EMPLOYEE&#95;INFO<br>ORGANIZATION&#95;CORRELATION<br>VALUE&#95;SET<br>ORGANIZATION<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-检查信息 | medtech&#95;ris&#95;report | EXAM&#95;TASK<br>EXAM&#95;ENCOUNTER<br>EXAM&#95;REPORT<br>EXAM&#95;CHARGE&#95;ITEM<br>EXAM&#95;ATTACHMENT<br>EXAM&#95;EQUIPMENT<br>VALUE&#95;SET<br>ORGANIZATION<br>basedata&#95;organization<br>EXAM&#95;CRITICAL&#95;VALUES |
| WiNEX-检查信息 | medtech&#95;ris&#95;report&#95;result | EXAM&#95;REPORT<br>EXAM&#95;TASK<br>EXAM&#95;ENCOUNTER<br>EXAM&#95;REGISTER&#95;ITEM<br>VALUE&#95;SET<br>ORGANIZATION<br>basedata&#95;organization |
| WiNEX-检查信息 | medtech&#95;ris&#95;report&#95;ext | sqlTable |
| WiNEX-检查信息 | medtech&#95;ris&#95;report&#95;picture | EXAM&#95;IMG&#95;RELATIONSHIP<br>EXAM&#95;REPORT<br>EXAM&#95;TASK<br>MODALITY&#95;PERF&#95;PROC&#95;STEP<br>EXAM&#95;ENCOUNTER<br>basedata&#95;organization |
| WiNEX-申请单(新) | surg&#95;req | INP&#95;SURGICAL&#95;PLAN<br>INP&#95;SURGICAL&#95;ANESTHESIA&#95;PLAN<br>INPATIENT&#95;ENCOUNTER<br>INP&#95;SURGICAL&#95;OPERATOR&#95;PLAN<br>INP&#95;CLI&#95;ORDER<br>VALUE&#95;SET<br>ORGANIZATION<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization<br>value&#95;mapping<br>SURGICAL&#95;ORDER&#95;ITEM<br>CLINICAL&#95;ORDER&#95;ITEM<br>CLINICAL&#95;ORDER<br>OUTPATIENT&#95;ENCOUNTER<br>PERSON<br>SURGICAL&#95;ANESTHESIA<br>SURGICAL&#95;OPERATOR |
| WiNEX-申请单(新) | medtech&#95;ris&#95;req | INPATIENT&#95;ENCOUNTER<br>VALUE&#95;SET<br>ORGANIZATION<br>EMPLOYEE&#95;INFO<br>INP&#95;CLI&#95;ORDER&#95;ITEM<br>INP&#95;CLI&#95;ORDER<br>CLINICAL&#95;SERVICE<br>CLINICAL&#95;SERVICE&#95;CATEGORY<br>INP&#95;EXAM&#95;ORDER&#95;ITEM&#95;EXAM&#95;ITEM<br>basedata&#95;organization<br>value&#95;mapping<br>EXAM&#95;ORDER&#95;ITEM<br>CLINICAL&#95;ORDER<br>OUTPATIENT&#95;ENCOUNTER<br>CLINICAL&#95;ORDER&#95;ITEM<br>PERSON<br>EXAM&#95;ORDER&#95;ITEM&#95;EXAM&#95;ITEM |
| WiNEX-申请单(新) | medtech&#95;lis&#95;req&#95;item | INP&#95;CLI&#95;ORDER&#95;ITEM<br>INP&#95;CLI&#95;ORDER<br>INPATIENT&#95;ENCOUNTER<br>VALUE&#95;SET<br>ORGANIZATION<br>EMPLOYEE&#95;INFO<br>CLINICAL&#95;SERVICE<br>CLINICAL&#95;SERVICE&#95;CATEGORY<br>basedata&#95;organization<br>value&#95;mapping<br>LABTEST&#95;ORDER&#95;ITEM<br>CLINICAL&#95;ORDER&#95;ITEM<br>CLINICAL&#95;ORDER<br>OUTPATIENT&#95;ENCOUNTER<br>PERSON |
| WiNEX-申请单(新) | medtech&#95;lis&#95;req | INP&#95;CLI&#95;ORDER&#95;ITEM<br>INP&#95;CLI&#95;ORDER<br>INPATIENT&#95;ENCOUNTER<br>VALUE&#95;SET<br>ORGANIZATION<br>EMPLOYEE&#95;INFO<br>CLINICAL&#95;SERVICE<br>CLINICAL&#95;SERVICE&#95;CATEGORY<br>basedata&#95;organization<br>value&#95;mapping<br>LABTEST&#95;ORDER&#95;ITEM<br>CLINICAL&#95;ORDER&#95;ITEM<br>CLINICAL&#95;ORDER<br>OUTPATIENT&#95;ENCOUNTER<br>PERSON |
| WiNEX-申请单(新) | medtech&#95;ris&#95;req&#95;item | INP&#95;CLI&#95;ORDER&#95;ITEM<br>INPATIENT&#95;ENCOUNTER<br>INP&#95;CLI&#95;ORDER<br>CLINICAL&#95;SERVICE<br>CLINICAL&#95;SERVICE&#95;CATEGORY<br>VALUE&#95;SET<br>ORGANIZATION<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization<br>value&#95;mapping<br>EXAM&#95;ORDER&#95;ITEM<br>CLINICAL&#95;ORDER&#95;ITEM<br>CLINICAL&#95;ORDER<br>OUTPATIENT&#95;ENCOUNTER<br>PERSON |
| WiNEX-住院电子病历 | inp&#95;emr&#95;section | INPATIENT&#95;EMR&#95;SECTION<br>INPATIENT&#95;EMR&#95;SET<br>INPATIENT&#95;ENCOUNTER<br>basedata&#95;organization<br>value&#95;mapping<br>VALUE&#95;SET |
| WiNEX-住院电子病历 | inp&#95;emr | INPATIENT&#95;EMR&#95;SET<br>INPATIENT&#95;ENCOUNTER<br>INPATIENT&#95;EMR&#95;RECORD<br>EMR&#95;CLASS<br>EMPLOYEE&#95;INFO<br>VALUE&#95;SET<br>ORGANIZATION<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-住院电子病历 | inp&#95;emr&#95;content | INPATIENT&#95;EMR&#95;SET<br>INP&#95;EMR&#95;ATTACHMENT<br>VALUE&#95;SET<br>INPATIENT&#95;EMR&#95;CONTENT<br>INPATIENT&#95;ENCOUNTER<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-住院电子病历 | inp&#95;emr&#95;section&#95;de | INP&#95;EMR&#95;SECTION&#95;DATA&#95;ELEMENT<br>INPATIENT&#95;EMR&#95;SET<br>INPATIENT&#95;ENCOUNTER<br>basedata&#95;organization |
| WiNEX-急诊会诊病历 | et&#95;emr | INPATIENT&#95;EMR&#95;SET<br>EMR&#95;CLASS<br>OUTPATIENT&#95;ENCOUNTER<br>EMPLOYEE&#95;INFO<br>VALUE&#95;SET<br>ORGANIZATION<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-急诊会诊病历 | et&#95;emr&#95;content | INPATIENT&#95;EMR&#95;SET<br>INP&#95;EMR&#95;ATTACHMENT<br>INPATIENT&#95;EMR&#95;CONTENT<br>OUTPATIENT&#95;ENCOUNTER<br>basedata&#95;organization |
| WiNEX-急诊会诊病历 | et&#95;emr&#95;section | INPATIENT&#95;EMR&#95;SECTION<br>INPATIENT&#95;EMR&#95;SET<br>OUTPATIENT&#95;ENCOUNTER<br>VALUE&#95;SET<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-急诊会诊病历 | et&#95;emr&#95;section&#95;de | INP&#95;EMR&#95;SECTION&#95;DATA&#95;ELEMENT<br>INPATIENT&#95;EMR&#95;SET<br>OUTPATIENT&#95;ENCOUNTER<br>basedata&#95;organization |
| WiNEX-急诊病历 | et&#95;emr | EMG&#95;EMR&#95;SET<br>EMR&#95;CLASS<br>EMG&#95;EMR&#95;RESOURCE<br>OUTPATIENT&#95;ENCOUNTER<br>VALUE&#95;SET<br>ORGANIZATION<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-急诊病历 | et&#95;emr&#95;content | EMG&#95;EMR&#95;CONTENT<br>EMG&#95;EMR&#95;SET<br>OUTPATIENT&#95;ENCOUNTER<br>EMG&#95;EMR&#95;RESOURCE<br>basedata&#95;organization<br>ORGANIZATION&#95;CORRELATION |
| WiNEX-急诊病历 | et&#95;emr&#95;section | EMG&#95;EMR&#95;SECTION<br>EMG&#95;EMR&#95;SET<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization<br>OUTPATIENT&#95;ENCOUNTER<br>value&#95;mapping<br>VALUE&#95;SET |
| WiNEX-急诊病历 | et&#95;emr&#95;section&#95;de | EMG&#95;EMR&#95;DATA&#95;ELEMENT<br>EMG&#95;EMR&#95;SET<br>VALUE&#95;SET<br>basedata&#95;organization |
| WiNEX-门急诊诊疗信息页 | outp&#95;emr&#95;trtip | OUTP&#95;EMR&#95;TRTIP<br>OUTP&#95;EMR&#95;TRTIP&#95;PERSONAL&#95;ADDR<br>OUTP&#95;EMR&#95;TRTIP&#95;ALLERGY<br>VALUE&#95;SET<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-门急诊诊疗信息页 | outp&#95;emr&#95;trtip&#95;diag | OUTP&#95;EMR&#95;TRTIP&#95;DIAG<br>OUTP&#95;EMR&#95;TRTIP<br>VALUE&#95;SET<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-门急诊诊疗信息页 | outp&#95;emr&#95;trtip&#95;surgery | OUTP&#95;EMR&#95;TRTIP&#95;SURGERY<br>OUTP&#95;EMR&#95;TRTIP<br>basedata&#95;organization |
| WiNEX-门急诊诊疗信息页 | outp&#95;emr&#95;trtip&#95;latest&#95;cost | OUTP&#95;EMR&#95;TRTIP&#95;LATEST&#95;COST<br>OUTP&#95;EMR&#95;TRTIP<br>basedata&#95;organization |
| WiNEX-门诊电子病历 | outp&#95;emr | EMR&#95;SET<br>OUTPATIENT&#95;ENCOUNTER<br>EMR&#95;TEMPLATE<br>EMR&#95;TEMPLATE&#95;CLASS<br>CLINICAL&#95;DOCUMENT<br>VALUE&#95;SET<br>ORGANIZATION<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-门诊电子病历 | outp&#95;emr&#95;content | EMR&#95;RECORD&#95;CONTENT<br>EMR&#95;SET<br>OUTPATIENT&#95;ENCOUNTER<br>VALUE&#95;SET<br>basedata&#95;organization<br>value&#95;mapping<br>ORGANIZATION&#95;CORRELATION |
| WiNEX-门诊电子病历 | outp&#95;emr&#95;section | OUTP&#95;EMR&#95;SECTION<br>EMR&#95;SET<br>OUTPATIENT&#95;ENCOUNTER<br>VALUE&#95;SET<br>basedata&#95;organization<br>EMPLOYEE&#95;INFO<br>value&#95;mapping |
| WiNEX-门诊电子病历 | outp&#95;emr&#95;section&#95;de | OUTP&#95;EMR&#95;DATA&#95;ELEMENT<br>EMR&#95;SET<br>OUTPATIENT&#95;ENCOUNTER<br>basedata&#95;organization |
| WiNEX -病案首页 | mahp&#95;chemotherapy | MAHP&#95;DMTS&#95;CHEMOTHERAPY<br>MAHP&#95;DMTS&#95;MAIN<br>basedata&#95;organization |
| WiNEX -病案首页 | mahp&#95;clin&#95;dx | MAHP&#95;DMTS&#95;CLINICAL&#95;DIAGNOSIS<br>MAHP&#95;DMTS&#95;MAIN<br>basedata&#95;organization |
| WiNEX -病案首页 | mahp&#95;clin&#95;surg | MAHP&#95;DMTS&#95;CLINICAL&#95;OPERATION<br>MAHP&#95;DMTS&#95;MAIN<br>basedata&#95;organization |
| WiNEX -病案首页 | mahp&#95;cost | MAHP&#95;DMTS&#95;COST<br>MAHP&#95;DMTS&#95;MAIN<br>basedata&#95;organization |
| WiNEX -病案首页 | mahp&#95;drug&#95;allergen | MAHP&#95;DMTS&#95;DRUG&#95;ALLERGEN<br>MAHP&#95;DMTS&#95;MAIN<br>basedata&#95;organization |
| WiNEX -病案首页 | mahp&#95;encounter | MAHP&#95;DMTS&#95;ENCOUNTER<br>MAHP&#95;DMTS&#95;MAIN<br>basedata&#95;organization |
| WiNEX -病案首页 | mahp&#95;gestation | MAHP&#95;DMTS&#95;GESTATION<br>MAHP&#95;DMTS&#95;MAIN<br>basedata&#95;organization |
| WiNEX -病案首页 | mahp&#95;tumour | MAHP&#95;DMTS&#95;TUMOUR<br>MAHP&#95;DMTS&#95;MAIN<br>basedata&#95;organization |
| WiNEX -病案首页 | mahp&#95;treatment | MAHP&#95;DMTS&#95;TREATMENT<br>MAHP&#95;DMTS&#95;MAIN<br>basedata&#95;organization |
| WiNEX -病案首页 | mahp&#95;icd&#95;dx | MAHP&#95;DMTS&#95;ICD&#95;DIAGNOSIS<br>MAHP&#95;DMTS&#95;MAIN<br>basedata&#95;organization |
| WiNEX -病案首页 | mahp&#95;transfusion | MAHP&#95;DMTS&#95;TRANSFUSION<br>MAHP&#95;DMTS&#95;MAIN<br>basedata&#95;organization |
| WiNEX -病案首页 | mahp&#95;icd&#95;surg | MAHP&#95;DMTS&#95;ICD&#95;OPERATION<br>MAHP&#95;DMTS&#95;MAIN<br>basedata&#95;organization |
| WiNEX -病案首页 | mahp&#95;icu | MAHP&#95;DMTS&#95;ICU<br>MAHP&#95;DMTS&#95;MAIN<br>basedata&#95;organization |
| WiNEX -病案首页 | mahp&#95;referral | MAHP&#95;DMTS&#95;REFERRAL<br>MAHP&#95;DMTS&#95;MAIN<br>basedata&#95;organization |
| WiNEX -病案首页 | mahp&#95;qc | MAHP&#95;DMTS&#95;QC<br>MAHP&#95;DMTS&#95;MAIN<br>basedata&#95;organization |
| WiNEX -病案首页 | mahp&#95;main | MAHP&#95;DMTS&#95;MAIN<br>INPATIENT&#95;ENCOUNTER<br>MAHP&#95;DMTS&#95;PATIENT<br>VALUE&#95;SET<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX -病案首页 | mahp&#95;patient | MAHP&#95;DMTS&#95;PATIENT<br>MAHP&#95;DMTS&#95;MAIN<br>basedata&#95;organization |
| WiNEX -病案首页 | mahp&#95;newborn | MAHP&#95;DMTS&#95;NEWBORN<br>MAHP&#95;DMTS&#95;MAIN<br>basedata&#95;organization |
| WiNEX -病案首页 | mahp&#95;medtech | MAHP&#95;DMTS&#95;EXAM<br>MAHP&#95;DMTS&#95;MAIN<br>basedata&#95;organization |
| WiNEX -病案首页 | mahp&#95;extension | MAHP&#95;DMTS&#95;EXTENSION<br>MAHP&#95;DMTS&#95;MAIN<br>MAHP&#95;ELEMENT<br>basedata&#95;organization |
| WiNEX -病案首页 | mahp&#95;appendix | sqlTable |
| WiNEX -病案首页 | mahp&#95;stat&#95;report | sqlTable |
| WiNEX-住院费用 | inp&#95;settlement | INPATIENT&#95;SETTLEMENT<br>INPATIENT&#95;ENCOUNTER<br>VALUE&#95;SET<br>ORGANIZATION<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-住院费用 | inp&#95;settlement&#95;detail | INPATIENT&#95;SETTLEMENT&#95;DETAIL<br>INPATIENT&#95;BED&#95;SERVICE<br>CHARGING&#95;ITEM&#95;CATEGORY<br>MEDICAL&#95;SERVICE<br>EMPLOYEE&#95;INFO<br>VALUE&#95;SET<br>ORGANIZATION<br>INSUR&#95;INP&#95;BILL&#95;DETAIL<br>INP&#95;SETTLEMENT&#95;DETAIL&#95;EXT<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-住院费用 | inp&#95;bill | INPATIENT&#95;BILL<br>INPATIENT&#95;ENCOUNTER<br>VALUE&#95;SET<br>EMPLOYEE&#95;INFO<br>INPATIENT&#95;BILL&#95;DETAIL<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-住院费用 | inp&#95;bill&#95;detail | INPATIENT&#95;BILL&#95;DETAIL<br>INPATIENT&#95;BED&#95;SERVICE<br>CHARGING&#95;ITEM&#95;CATEGORY<br>SUBSTANCE<br>MEDICAL&#95;SERVICE<br>INPATIENT&#95;ENCOUNTER<br>EMPLOYEE&#95;INFO<br>ORGANIZATION<br>INPATIENT&#95;BILL&#95;DETAIL&#95;EXT<br>VALUE&#95;SET<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-住院费用 | inp&#95;settlement&#95;payment | SETTLEMENT&#95;PAYMENT<br>MED&#95;INSTI&#95;PAYMENT&#95;METHOD<br>INPATIENT&#95;SETTLEMENT<br>INPATIENT&#95;ENCOUNTER<br>ORGANIZATION&#95;CORRELATION<br>basedata&#95;organization |
| WiNEX-住院费用 | inp&#95;settlement&#95;x&#95;invoice | INP&#95;INVOICE<br>INP&#95;ELECTRONIC&#95;INVOICE&#95;EXT<br>INP&#95;BIZ&#95;SETTLEMENT&#95;INVOICE<br>INPATIENT&#95;SETTLEMENT<br>INPATIENT&#95;ENCOUNTER<br>ORGANIZATION&#95;CORRELATION<br>basedata&#95;organization |
| WiNEX-医保结算单 | insur&#95;settlement&#95;reim&#95;detail | SETTLEMENT&#95;INSUR&#95;REIM&#95;DETAIL<br>SETTLEMENT<br>SETTLEMENT&#95;ENCOUNTER<br>OUTPATIENT&#95;ENCOUNTER<br>basedata&#95;organization<br>VALUE&#95;SET<br>value&#95;mapping<br>ORGANIZATION |
| WiNEX-医保结算单 | insur&#95;settlement&#95;reim&#95;item | SETTLEMENT&#95;INSUR&#95;REIM&#95;ITEM<br>SETTLEMENT&#95;INSUR&#95;REIM&#95;DETAIL<br>SETTLEMENT<br>SETTLEMENT&#95;ENCOUNTER<br>OUTPATIENT&#95;ENCOUNTER<br>basedata&#95;organization |
| WiNEX-医保结算单 | inp&#95;insur&#95;sett&#95;reim&#95;detail | INP&#95;SETT&#95;INSUR&#95;REIM&#95;DETAIL<br>INPATIENT&#95;SETTLEMENT<br>INPATIENT&#95;ENCOUNTER<br>ORGANIZATION&#95;CORRELATION<br>basedata&#95;organization<br>value&#95;mapping<br>VALUE&#95;SET |
| WiNEX-医保结算单 | inp&#95;insur&#95;sett&#95;reim&#95;item | INP&#95;SETT&#95;INSUR&#95;REIM&#95;ITEM<br>INP&#95;SETT&#95;INSUR&#95;REIM&#95;DETAIL<br>INPATIENT&#95;SETTLEMENT<br>INPATIENT&#95;ENCOUNTER<br>ORGANIZATION&#95;CORRELATION<br>basedata&#95;organization |
| WiNEX-费用票据 | outp&#95;invoice | INVOICE<br>VALUE&#95;SET<br>basedata&#95;organization |
| WiNEX-费用票据 | outp&#95;invoice&#95;fin&#95;detail | INVOICE&#95;ISSUE&#95;FINANCE&#95;DETAIL<br>INVOICE<br>VALUE&#95;SET<br>basedata&#95;organization |
| WiNEX-费用票据 | inp&#95;invoice | INP&#95;INVOICE<br>VALUE&#95;SET<br>basedata&#95;organization |
| WiNEX-费用票据 | inp&#95;invoice&#95;fin&#95;detail | INP&#95;INVOICE&#95;ISSUE&#95;FIN&#95;DETAIL<br>INP&#95;INVOICE<br>basedata&#95;organization |
| WiNEX-门诊费用 | outp&#95;settlement | SETTLEMENT<br>CHARGING&#95;WINDOW<br>VALUE&#95;SET<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-门诊费用 | outp&#95;settlement&#95;detail | SETTLEMENT&#95;DETAIL<br>CHARGING&#95;ITEM<br>MEDICINE<br>CHARGING&#95;ITEM&#95;CATEGORY<br>MEDICAL&#95;SERVICE<br>OUTPATIENT&#95;ENCOUNTER<br>ORGANIZATION<br>EMPLOYEE&#95;INFO<br>VALUE&#95;SET<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-门诊费用 | outp&#95;bill | BILL<br>VALUE&#95;SET<br>BILL&#95;DETAIL<br>OUTPATIENT&#95;ENCOUNTER<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-门诊费用 | outp&#95;bill&#95;detail | BILL&#95;DETAIL<br>CHARGING&#95;ITEM<br>CHARGING&#95;ITEM&#95;CATEGORY<br>MEDICINE<br>MEDICAL&#95;SERVICE<br>ORGANIZATION<br>VALUE&#95;SET<br>OUTPATIENT&#95;ENCOUNTER<br>basedata&#95;organization<br>value&#95;mapping |
| WiNEX-门诊费用 | outp&#95;svc&#95;purch&#95;order | SERVICE&#95;PURCH&#95;ORDER<br>VALUE&#95;SET<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization<br>OUTPATIENT&#95;ENCOUNTER |
| WiNEX-门诊费用 | outp&#95;svc&#95;purch&#95;order&#95;dtl | SERVICE&#95;PURCH&#95;ORDER&#95;DETAIL<br>VALUE&#95;SET<br>basedata&#95;organization |
| WiNEX-统一收费 | uni&#95;charge | CHARGE<br>VALUE&#95;SET<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization |
| WiNEX-统一收费 | uni&#95;payment | PAYMENT<br>MED&#95;INSTI&#95;PAYMENT&#95;METHOD<br>EMPLOYEE&#95;INFO<br>VALUE&#95;SET<br>basedata&#95;organization |
| WiNEX-药品库存 | med&#95;stock&#95;batch | MEDICINE&#95;STOCK&#95;BATCH<br>VALUE&#95;SET<br>basedata&#95;organization |
| WiNEX-药品库存 | med&#95;stock&#95;batch&#95;dtl | MEDICINE&#95;STOCK&#95;BATCH&#95;DETAIL<br>basedata&#95;organization |
| WiNEX-药品库存 | med&#95;stock&#95;batch&#95;prc&#95;trc | MEDICINE&#95;STOCK&#95;BAT&#95;PRICE&#95;TRACE<br>basedata&#95;organization |
| WiNEX-药品库存 | med&#95;stock&#95;batch&#95;trc | MEDICINE&#95;STOCK&#95;BATCH&#95;TRACE<br>VALUE&#95;SET<br>basedata&#95;organization |
| WiNEX-药品库存 | med&#95;pur&#95;stock&#95;in&#95;bill | MED&#95;PURCHASE&#95;STOCK&#95;IN&#95;BILL<br>basedata&#95;organization<br>VALUE&#95;SET |
| WiNEX-药品库存 | med&#95;pur&#95;stock&#95;in&#95;bill&#95;dtl | MED&#95;PURCHASE&#95;STOCK&#95;BILL&#95;DETAIL<br>basedata&#95;organization<br>VALUE&#95;SET |
| WiNEX-科研项目 | gcp&#95;proj&#95;info | RESEARCH&#95;PROJECT<br>VALUE&#95;SET<br>ORGANIZATION<br>EMPLOYEE&#95;INFO<br>basedata&#95;organization |
