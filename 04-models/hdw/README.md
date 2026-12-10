# HDW · 数据模型

由 hdw-163 MCP 直读 `HOSPITAL_HDW_GA2604` / schema `public` catalog 生成，查询时间 2026-12-10；共 946 个对象（945 张表 + `value_mapping` 视图）。
已排除临时/备份对象（`staging_*`、`tmp_*`、`_bak*`）。字段、类型、非空、默认值、主键与注释已核实；业务语义与外键约束待核实。

| 业务前缀 | 表数 | 入口 |
| --- | ---: | --- |
| ae | 10 | [ae/](ae/README.md) |
| anes | 2 | [anes/](anes/README.md) |
| ar | 3 | [ar/](ar/README.md) |
| art | 1 | [art/](art/README.md) |
| basedata | 56 | [basedata/](basedata/README.md) |
| bdi | 1 | [bdi/](bdi/README.md) |
| bi | 3 | [bi/](bi/README.md) |
| bld | 17 | [bld/](bld/README.md) |
| bs | 1 | [bs/](bs/README.md) |
| burn | 1 | [burn/](burn/README.md) |
| chart | 4 | [chart/](chart/README.md) |
| child | 3 | [child/](child/README.md) |
| chrg | 1 | [chrg/](chrg/README.md) |
| cli | 2 | [cli/](cli/README.md) |
| clin | 4 | [clin/](clin/README.md) |
| code | 1 | [code/](code/README.md) |
| composite | 1 | [composite/](composite/README.md) |
| consult | 5 | [consult/](consult/README.md) |
| coop | 1 | [coop/](coop/README.md) |
| cp | 9 | [cp/](cp/README.md) |
| crm | 5 | [crm/](crm/README.md) |
| crv | 1 | [crv/](crv/README.md) |
| cv | 9 | [cv/](cv/README.md) |
| cvd | 11 | [cvd/](cvd/README.md) |
| derm | 3 | [derm/](derm/README.md) |
| dial | 9 | [dial/](dial/README.md) |
| dict | 61 | [dict/](dict/README.md) |
| disease | 2 | [disease/](disease/README.md) |
| dna | 1 | [dna/](dna/README.md) |
| drgs | 7 | [drgs/](drgs/README.md) |
| ec3 | 5 | [ec3/](ec3/README.md) |
| ecmo | 4 | [ecmo/](ecmo/README.md) |
| emr | 4 | [emr/](emr/README.md) |
| enc | 4 | [enc/](enc/README.md) |
| endocr | 2 | [endocr/](endocr/README.md) |
| erds | 2 | [erds/](erds/README.md) |
| et | 24 | [et/](et/README.md) |
| eye-caseinfo | 1 | [eye-caseinfo/](eye-caseinfo/README.md) |
| fin | 2 | [fin/](fin/README.md) |
| fu | 2 | [fu/](fu/README.md) |
| gyn | 3 | [gyn/](gyn/README.md) |
| hai | 40 | [hai/](hai/README.md) |
| hrp | 12 | [hrp/](hrp/README.md) |
| hsct | 2 | [hsct/](hsct/README.md) |
| htx | 3 | [htx/](htx/README.md) |
| hvc | 2 | [hvc/](hvc/README.md) |
| hx | 2 | [hx/](hx/README.md) |
| icu | 11 | [icu/](icu/README.md) |
| idms | 1 | [idms/](idms/README.md) |
| ids | 3 | [ids/](ids/README.md) |
| immun | 3 | [immun/](immun/README.md) |
| infect | 4 | [infect/](infect/README.md) |
| inp | 89 | [inp/](inp/README.md) |
| instr | 14 | [instr/](instr/README.md) |
| insur | 3 | [insur/](insur/README.md) |
| ioc | 2 | [ioc/](ioc/README.md) |
| ltx | 3 | [ltx/](ltx/README.md) |
| lutx | 3 | [lutx/](lutx/README.md) |
| ma | 2 | [ma/](ma/README.md) |
| mahp | 26 | [mahp/](mahp/README.md) |
| manu | 6 | [manu/](manu/README.md) |
| maupld | 2 | [maupld/](maupld/README.md) |
| med | 20 | [med/](med/README.md) |
| medtech | 74 | [medtech/](medtech/README.md) |
| mh | 7 | [mh/](mh/README.md) |
| monitor | 1 | [monitor/](monitor/README.md) |
| mras | 8 | [mras/](mras/README.md) |
| neu | 5 | [neu/](neu/README.md) |
| nis | 14 | [nis/](nis/README.md) |
| nsqi | 1 | [nsqi/](nsqi/README.md) |
| ntr | 6 | [ntr/](ntr/README.md) |
| obs | 5 | [obs/](obs/README.md) |
| ods | 1 | [ods/](ods/README.md) |
| onc | 12 | [onc/](onc/README.md) |
| oper | 4 | [oper/](oper/README.md) |
| ophth | 4 | [ophth/](ophth/README.md) |
| opo | 3 | [opo/](opo/README.md) |
| outer | 7 | [outer/](outer/README.md) |
| outp | 71 | [outp/](outp/README.md) |
| pa | 3 | [pa/](pa/README.md) |
| pain | 3 | [pain/](pain/README.md) |
| pe | 34 | [pe/](pe/README.md) |
| person | 15 | [person/](person/README.md) |
| pharm | 7 | [pharm/](pharm/README.md) |
| pis | 5 | [pis/](pis/README.md) |
| psq | 4 | [psq/](psq/README.md) |
| puncture | 1 | [puncture/](puncture/README.md) |
| rad | 3 | [rad/](rad/README.md) |
| raod | 6 | [raod/](raod/README.md) |
| ref | 3 | [ref/](ref/README.md) |
| referral | 5 | [referral/](referral/README.md) |
| rehab | 2 | [rehab/](rehab/README.md) |
| ren | 7 | [ren/](ren/README.md) |
| req | 1 | [req/](req/README.md) |
| resp | 1 | [resp/](resp/README.md) |
| rh | 1 | [rh/](rh/README.md) |
| rmt | 2 | [rmt/](rmt/README.md) |
| rtx | 3 | [rtx/](rtx/README.md) |
| sd | 3 | [sd/](sd/README.md) |
| sdqc | 5 | [sdqc/](sdqc/README.md) |
| service | 1 | [service/](service/README.md) |
| settlement | 2 | [settlement/](settlement/README.md) |
| ssr | 1 | [ssr/](ssr/README.md) |
| sterile | 1 | [sterile/](sterile/README.md) |
| stom | 4 | [stom/](stom/README.md) |
| supply | 17 | [supply/](supply/README.md) |
| surg | 19 | [surg/](surg/README.md) |
| sys | 1 | [sys/](sys/README.md) |
| treatment | 5 | [treatment/](treatment/README.md) |
| triage | 4 | [triage/](triage/README.md) |
| trt | 1 | [trt/](trt/README.md) |
| tum | 3 | [tum/](tum/README.md) |
| uni | 2 | [uni/](uni/README.md) |
| value | 3 | [value/](value/README.md) |
| vte | 4 | [vte/](vte/README.md) |

说明：表级文件按表名首个下划线前的业务前缀分目录；One Table, One File。

## 历史 DF 作业快照

以下 7 个根目录文件为早期从 DataFactory 作业 JSON 提取的待核实快照，已被上表 catalog 核实文档取代，仅保留作追溯：

| 文件 | 对应新文档 |
| --- | --- |
| [basedata_organization.md](basedata_organization.md) | [basedata_organization](basedata/basedata_organization.md) |
| [person.md](person.md) | [person](person/person.md) |
| [person_address.md](person_address.md) | [person_address](person/person_address.md) |
| [person_contact.md](person_contact.md) | [person_contact](person/person_contact.md) |
| [person_identification.md](person_identification.md) | [person_identification](person/person_identification.md) |
| [person_identity.md](person_identity.md) | [person_identity](person/person_identity.md) |
| [value_mapping.md](value_mapping.md) | [value_mapping](value/value_mapping.md) |
