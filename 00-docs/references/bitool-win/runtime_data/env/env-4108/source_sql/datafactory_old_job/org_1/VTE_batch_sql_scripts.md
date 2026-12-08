# 作业: VTE_batch - SQL脚本

共 4 个子作业

## 子作业 1 (job509380228646140006 - CONFIG_SCALE定时同步)

目标表：CONFIG_SCALE


```sql
select
CONFIG_SCALE.id `id`,
CONFIG_SCALE.scale_code `scale_code`,
CONFIG_SCALE.scale_type `scale_type`,
CONFIG_SCALE.scale_name `scale_name`,
CONFIG_SCALE.scale_alias `scale_alias`,
CONFIG_SCALE.standard_basis `standard_basis`,
CONFIG_SCALE.standard_basis_code `standard_basis_code`,
cast(CONFIG_SCALE.order_num as INTEGER) `order_num`,
cast(CONFIG_SCALE.is_main as INTEGER) `is_main`,
cast(CONFIG_SCALE.icon as STRING) `icon`,
CONFIG_SCALE.table_type_id `table_type_id`,
cast(CONFIG_SCALE.unit as INTEGER) `unit`,
cast(CONFIG_SCALE.notes as STRING) `notes`,
cast(CONFIG_SCALE.is_deleted as INTEGER) `is_deleted`,
CONFIG_SCALE.creator `creator`,
CONFIG_SCALE.create_time `create_time`,
CONFIG_SCALE.modifier `modifier`,
CONFIG_SCALE.modify_time `modify_time`,
cast(CONFIG_SCALE.scale_avail_type as INTEGER) `scale_avail_type`,
CONFIG_SCALE.step_show `step_show`,
now() `lake_modified_at`,
cast(0 as INTEGER) `lake_del_flag`
from
`CONFIG_SCALE` `CONFIG_SCALE`
```

## 子作业 2 (job509380232941107202 - SCALE_REPORT_ITEM定时同步)

目标表：SCALE_REPORT_ITEM


```sql
select
SCALE_REPORT_ITEM.id `id`,
SCALE_REPORT_ITEM.report_id `report_id`,
SCALE_REPORT_ITEM.eval_id `eval_id`,
SCALE_REPORT_ITEM.item_code `item_code`,
SCALE_REPORT_ITEM.item_name `item_name`,
SCALE_REPORT_ITEM.item_short `item_short`,
cast(SCALE_REPORT_ITEM.order_num as INTEGER) `order_num`,
SCALE_REPORT_ITEM.selected `selected`,
SCALE_REPORT_ITEM.eval_user_code `eval_user_code`,
SCALE_REPORT_ITEM.risk_desc `risk_desc`,
SCALE_REPORT_ITEM.score `score`,
SCALE_REPORT_ITEM.entry_code `entry_code`,
SCALE_REPORT_ITEM.entry_name `entry_name`,
SCALE_REPORT_ITEM.is_deleted `is_deleted`,
SCALE_REPORT_ITEM.creator `creator`,
SCALE_REPORT_ITEM.create_time `create_time`,
SCALE_REPORT_ITEM.modifier `modifier`,
SCALE_REPORT_ITEM.modify_time `modify_time`,
SCALE_REPORT_ITEM.eval_user_name `eval_user_name`,
cast(SCALE_REPORT_ITEM.updated as INTEGER) `updated`,
cast(SCALE_REPORT_ITEM.index_num as INTEGER) `index_num`,
SCALE_REPORT_ITEM.group_code `group_code`,
SCALE_REPORT_ITEM.eval_role `eval_role`,
SCALE_REPORT_ITEM.auto_item `auto_item`,
cast(SCALE_REPORT_ITEM.timetemp as STRING) `timetemp`,
now() `lake_modified_at`,
cast(0 as INTEGER) `lake_del_flag`
from
`SCALE_REPORT_ITEM` `SCALE_REPORT_ITEM`
where
binary_time(SCALE_REPORT_ITEM.timetemp) BETWEEN ${lowerbound}  
AND ${upperbound}
```

## 子作业 3 (job509380230793623555 - SCALE_REPORT定时同步)

目标表：SCALE_REPORT


```sql
select
SCALE_REPORT.id `id`,
SCALE_REPORT.yljgdm `yljgdm`,
SCALE_REPORT.scale_code `scale_code`,
SCALE_REPORT.scale_name `scale_name`,
SCALE_REPORT.eval_user_name `eval_user_name`,
SCALE_REPORT.eval_date `eval_date`,
SCALE_REPORT.eval_reason_code `eval_reason_code`,
SCALE_REPORT.eval_role `eval_role`,
SCALE_REPORT.audit_user_name `audit_user_name`,
SCALE_REPORT.audit_date `audit_date`,
SCALE_REPORT.audit_role `audit_role`,
cast(SCALE_REPORT.status as INTEGER) `status`,
SCALE_REPORT.sys_id `sys_id`,
SCALE_REPORT.lsnid `lsnid`,
SCALE_REPORT.dfyj `dfyj`,
SCALE_REPORT.merge_mark `merge_mark`,
SCALE_REPORT.del_reason `del_reason`,
SCALE_REPORT.del_user_code `del_user_code`,
SCALE_REPORT.chain_id `chain_id`,
cast(SCALE_REPORT.eval_count as INTEGER) `eval_count`,
cast(SCALE_REPORT.unit as INTEGER) `unit`,
SCALE_REPORT.is_deleted `is_deleted`,
SCALE_REPORT.creator `creator`,
SCALE_REPORT.modifier `modifier`,
SCALE_REPORT.create_time `create_time`,
SCALE_REPORT.modify_time `modify_time`,
SCALE_REPORT.jzlsh `jzlsh`,
cast(SCALE_REPORT.scale_json as STRING) `scale_json`,
SCALE_REPORT.audit_user_code `audit_user_code`,
SCALE_REPORT.eval_user_code `eval_user_code`,
SCALE_REPORT.del_user_name `del_user_name`,
SCALE_REPORT.score `score`,
SCALE_REPORT.eval_reason_name `eval_reason_name`,
SCALE_REPORT.scale_alias `scale_alias`,
cast(SCALE_REPORT.risk_level as INTEGER) `risk_level`,
SCALE_REPORT.risk_name `risk_name`,
SCALE_REPORT.auto_eval `auto_eval`,
SCALE_REPORT.scale_type `scale_type`,
SCALE_REPORT.flow_report_id `flow_report_id`,
SCALE_REPORT.step `step`,
cast(SCALE_REPORT.timetemp as STRING) `timetemp`,
now() `lake_modified_at`,
cast(0 as INTEGER) `lake_del_flag`
from
`SCALE_REPORT` `SCALE_REPORT`
where
binary_time(SCALE_REPORT.timetemp) BETWEEN ${lowerbound}  
AND ${upperbound}
```

## 子作业 4 (job509380235088590853 - VTE_DICT_LBPGBZ定时同步)

目标表：VTE_DICT_LBPGBZ


```sql
select
cast(VTE_DICT_LBPGBZ.lbiaokey as INTEGER) `lbiaokey`,
VTE_DICT_LBPGBZ.lbiaodm `lbiaodm`,
VTE_DICT_LBPGBZ.pgdm `pgdm`,
VTE_DICT_LBPGBZ.pgmc `pgmc`,
VTE_DICT_LBPGBZ.pgbz `pgbz`,
VTE_DICT_LBPGBZ.tmfzdm `tmfzdm`,
VTE_DICT_LBPGBZ.jsgz `jsgz`,
VTE_DICT_LBPGBZ.jsgzms `jsgzms`,
VTE_DICT_LBPGBZ.czrydm `czrydm`,
VTE_DICT_LBPGBZ.czrymc `czrymc`,
VTE_DICT_LBPGBZ.`maxvalue` `maxvalue`,
VTE_DICT_LBPGBZ.`minvalue` `minvalue`,
VTE_DICT_LBPGBZ.yfcs `yfcs`,
VTE_DICT_LBPGBZ.bzcc `bzcc`,
cast(VTE_DICT_LBPGBZ.isdisplay as INTEGER) `isdisplay`,
VTE_DICT_LBPGBZ.jlsj `jlsj`,
VTE_DICT_LBPGBZ.gxrq `gxrq`,
VTE_DICT_LBPGBZ.jlzt `jlzt`,
cast(VTE_DICT_LBPGBZ.lsnid as BIGINT) `lsnid`,
cast(VTE_DICT_LBPGBZ.pgyxj as INTEGER) `pgyxj`,
now() `lake_modified_at`,
cast(0 as INTEGER) `lake_del_flag`
from
`VTE_DICT_LBPGBZ` `VTE_DICT_LBPGBZ`
```

