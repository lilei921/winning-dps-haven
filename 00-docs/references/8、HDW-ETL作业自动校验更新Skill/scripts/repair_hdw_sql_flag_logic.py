from __future__ import annotations

import argparse
import json
from datetime import datetime
from pathlib import Path


YES = "'98175'"
NO = "'98176'"


UNRESOLVED_STANDARDS = [
    {
        "script": "ANES_EXEC_QCTAG_RPT_副本.sql",
        "field": "NULLIPARA_FLAG",
        "standard": "现有麻醉/手术 ODS 元数据未发现产次、孕产史字段；先按非初产妇 98176 输出。",
        "needed_kb": "补充产科病历/孕产史/分娩登记源表与字段映射。",
    },
    {
        "script": "OPER_EXEC_QCTAG_RPT_副本.sql",
        "field": "CLINIC_PATH_FLAG",
        "standard": "现有 ODS 元数据未发现临床路径入径/变异字段；先按未纳入 98176 输出。",
        "needed_kb": "补充临床路径执行/入径/退出/变异记录源表与字段映射。",
    },
    {
        "script": "OPER_EXEC_QCTAG_RPT_副本.sql",
        "field": "PLAN_REOP_FLAG",
        "standard": "现有 ODS 元数据仅有再次手术和非计划再次手术，未发现计划再次手术来源；先按否 98176 输出。",
        "needed_kb": "补充计划再次手术申请/医嘱/手术安排来源字段。",
    },
    {
        "script": "OPER_EXEC_QCTAG_RPT_副本.sql",
        "field": "ORGAN_TXPL_OPER_FLAG / DBD_DONOR_FLAG / DCD_DONOR_FLAG / DBCD_DONOR_FLAG / PNF_FLAG / DGF_FLAG",
        "standard": "现有手术、麻醉、质控 ODS 元数据未发现器官移植、供体类型、PNF/DGF 结构化字段；先按否 98176 输出，器官字段输出 NULL。",
        "needed_kb": "补充器官移植登记、供体信息、移植物功能评估源表与字典映射。",
    },
    {
        "script": "OPER_EXEC_QCTAG_RPT_副本.sql",
        "field": "INTRAOP_DEV_AE_FLAG / AIRT_SURG_FLAG / AIRT_CONV_FLAG",
        "standard": "未发现术中设备不良事件、气道手术、气道转换的专用结构化来源；先按否 98176 输出。",
        "needed_kb": "补充术中不良事件、设备事件、气道手术/气道转换记录源表与字段映射。",
    },
]


def replace_once(text: str, old: str, new: str, path: Path) -> str:
    if old not in text:
        raise RuntimeError(f"未找到待替换片段: {path.name}: {old[:80]}")
    return text.replace(old, new, 1)


def replace_all(text: str, old: str, new: str, path: Path, minimum: int = 1) -> str:
    count = text.count(old)
    if count < minimum:
        raise RuntimeError(f"待替换片段数量不足: {path.name}: {old[:80]} count={count}")
    return text.replace(old, new)


def patch_anes_exec(path: Path) -> None:
    text = path.read_text(encoding="utf-8")
    replacements = {
        "    '' as ANES_COUNT_FLAG,": f"    {YES} as ANES_COUNT_FLAG,",
        "    '' as ANES_DEPT_FLAG,": (
            "    CASE\n"
            "    WHEN COALESCE(A.DEPTNAME, '') LIKE '%麻醉%' THEN '98175'\n"
            "    ELSE '98176'\n"
            "  END as ANES_DEPT_FLAG,"
        ),
        "    '' as REGIONAL_ANES_FLAG,": (
            "    CASE\n"
            "    WHEN COALESCE(am.NAME, '') ~ '(区域|阻滞|神经|椎管|硬膜外|腰麻|蛛网膜|腰硬)'\n"
            "      OR COALESCE(E.ANAESTYPEDETAIL::text, '') ~ '(区域|阻滞|神经|椎管|硬膜外|腰麻|蛛网膜|腰硬)'\n"
            "    THEN '98175'\n"
            "    ELSE '98176'\n"
            "  END as REGIONAL_ANES_FLAG,"
        ),
        "    '' as NERVE_BLOCK_FLAG,": (
            "    CASE\n"
            "    WHEN COALESCE(am.NAME, '') ~ '(神经|臂丛|阻滞)'\n"
            "      OR COALESCE(E.ANAESTYPEDETAIL::text, '') ~ '(神经|臂丛|阻滞)'\n"
            "    THEN '98175'\n"
            "    ELSE '98176'\n"
            "  END as NERVE_BLOCK_FLAG,"
        ),
        "    '' as INTRASPINAL_ANES_FLAG,": (
            "    CASE\n"
            "    WHEN COALESCE(am.NAME, '') ~ '(椎管|硬膜外|腰麻|蛛网膜|腰硬)'\n"
            "      OR COALESCE(E.ANAESTYPEDETAIL::text, '') ~ '(椎管|硬膜外|腰麻|蛛网膜|腰硬)'\n"
            "    THEN '98175'\n"
            "    ELSE '98176'\n"
            "  END as INTRASPINAL_ANES_FLAG,"
        ),
        "    '' as PRE_VISIT_FLAG,": (
            "    CASE\n"
            "    WHEN COALESCE(E.PRE_ANE_VISIT_SELECTIVE::text, '') = '1'\n"
            "      OR TRIM(COALESCE(E.PRE_ANE_VISIT_REASON::text, '')) <> ''\n"
            "    THEN '98175'\n"
            "    ELSE '98176'\n"
            "  END as PRE_VISIT_FLAG,"
        ),
        "    '' as TEMP_MONITOR_FLAG,": (
            "    CASE\n"
            "    WHEN TRIM(COALESCE(C.T::text, '')) <> ''\n"
            "      OR TRIM(COALESCE(E.DURING_ANES_LOW_TEMP::text, '')) <> ''\n"
            "      OR TRIM(COALESCE(E.DURING_LOW_TEMP_REASON::text, '')) <> ''\n"
            "    THEN '98175'\n"
            "    ELSE '98176'\n"
            "  END as TEMP_MONITOR_FLAG,"
        ),
        "    '' as INTRAOP_TRANS_FLAG,": (
            "    CASE\n"
            "    WHEN COALESCE(E.ALLOGNEIC_BLOOD_TRANSFUSION::text, '') = '1'\n"
            "      OR COALESCE(E.BLOOD_TRANSFUSION_400::text, '') = '1'\n"
            "      OR (COALESCE(C.BLOOD::text, '') ~ '^[0-9]+(\\.[0-9]+)?$' AND C.BLOOD::numeric > 0)\n"
            "      OR (COALESCE(C.BLOODIN::text, '') ~ '^[0-9]+(\\.[0-9]+)?$' AND C.BLOODIN::numeric > 0)\n"
            "      OR (COALESCE(C.REDSUSPENSION::text, '') ~ '^[0-9]+(\\.[0-9]+)?$' AND C.REDSUSPENSION::numeric > 0)\n"
            "      OR (COALESCE(C.PLASMA::text, '') ~ '^[0-9]+(\\.[0-9]+)?$' AND C.PLASMA::numeric > 0)\n"
            "      OR (COALESCE(C.CRYOPRECIPITATE::text, '') ~ '^[0-9]+(\\.[0-9]+)?$' AND C.CRYOPRECIPITATE::numeric > 0)\n"
            "      OR (COALESCE(C.BLOODPLATELET::text, '') ~ '^[0-9]+(\\.[0-9]+)?$' AND C.BLOODPLATELET::numeric > 0)\n"
            "    THEN '98175'\n"
            "    ELSE '98176'\n"
            "  END as INTRAOP_TRANS_FLAG,"
        ),
        "    '' as AUTOTRANS_FLAG,": (
            "    CASE\n"
            "    WHEN COALESCE(E.AUTOLOG_BLOOD_TRANSFUSN::text, '') = '1'\n"
            "      OR COALESCE(E.AUTOLOGOUS_BLOOD_400::text, '') = '1'\n"
            "      OR (COALESCE(C.AUTOBLOOD::text, '') ~ '^[0-9]+(\\.[0-9]+)?$' AND C.AUTOBLOOD::numeric > 0)\n"
            "    THEN '98175'\n"
            "    ELSE '98176'\n"
            "  END as AUTOTRANS_FLAG,"
        ),
        "    '' as ALLERGY_EPI_FLAG,": (
            "    CASE\n"
            "    WHEN COALESCE(E.SEVERE_ALRGY_IN_ANES::text, '') = '1'\n"
            "      AND TRIM(COALESCE(E.INTRAOPR_MED_EXEC::text, '')) <> ''\n"
            "    THEN '98175'\n"
            "    ELSE '98176'\n"
            "  END as ALLERGY_EPI_FLAG,"
        ),
        "    '' as VAS_LE3_FLAG,": (
            "    CASE\n"
            "    WHEN COALESCE(E.ANALGESIAEFFECT::text, '') ~ '^[0-9]+(\\.[0-9]+)?$'\n"
            "      AND E.ANALGESIAEFFECT::numeric <= 3 THEN '98175'\n"
            "    WHEN COALESCE(E.VAS_SCORE_AFT_OPER::text, '') ~ '^[0-9]+(\\.[0-9]+)?$'\n"
            "      AND E.VAS_SCORE_AFT_OPER::numeric <= 3 THEN '98175'\n"
            "    ELSE '98176'\n"
            "  END as VAS_LE3_FLAG,"
        ),
        "    '' as NULLIPARA_FLAG,": f"    {NO} as NULLIPARA_FLAG,",
    }
    for old, new in replacements.items():
        text = replace_once(text, old, new, path)
    path.write_text(text, encoding="utf-8")


def patch_outp(path: Path) -> None:
    text = path.read_text(encoding="utf-8")
    text = replace_once(
        text,
        "    '' AS CMPL_FLAG,",
        "    CASE WHEN COALESCE(C.IS_COMPLICATION::text, '') = '1' THEN '98175' ELSE '98176' END AS CMPL_FLAG,",
        path,
    )
    text = replace_once(
        text,
        "    '' AS INCIS_C1_SURG_FLAG,",
        (
            "    case when COALESCE(A.CUTLEVEL::text, '') = '1'\n"
            "      then '98175' else '98176'\n"
            "    end AS INCIS_C1_SURG_FLAG,"
        ),
        path,
    )
    text = replace_once(
        text,
        "    '' AS OPER_CMPL_FLAG,",
        "    CASE WHEN COALESCE(C.IS_COMPLICATION::text, '') = '1' THEN '98175' ELSE '98176' END AS OPER_CMPL_FLAG,",
        path,
    )
    path.write_text(text, encoding="utf-8")


def patch_oper_room(path: Path) -> None:
    text = path.read_text(encoding="utf-8")
    text = replace_once(
        text,
        "    NULLIF(R.OUTOPERROOMTIME, '')::TIMESTAMP as ROOM_EXITED_AT,\n",
        (
            "    NULLIF(R.OUTOPERROOMTIME, '')::TIMESTAMP as ROOM_EXITED_AT,\n"
            "    COALESCE(NULLIF(R.OPERSTARTTIME, '')::TIMESTAMP, NULLIF(TH_BUSI_OPERATION_INFO.CREATETIME, '')::TIMESTAMP) as RECORD_DATE,\n"
        ),
        path,
    )
    text = replace_once(text, "    '${HOSPITAL_SOID}' as HOSP_SCOPE_SOID,", "    org.id as HOSP_SCOPE_SOID,", path)
    text = replace_once(text, "    COALESCE(${YQDM_5XSM}, '${HOSPITAL_SOID}') as HOSPITAL_SOID,", "    org.id as HOSPITAL_SOID,", path)
    text = replace_once(
        text,
        "left join ods_wn_sm.TH_BUSI_OPERATION_SCHED S on TH_BUSI_OPERATION_INFO.REGOPTID = S.REGOPTID;",
        (
            "left join ods_wn_sm.TH_BUSI_OPERATION_SCHED S on TH_BUSI_OPERATION_INFO.REGOPTID = S.REGOPTID\n"
            "left join ods_wn_sm.TH_BASIC_SYS_ENTY H on TH_BUSI_OPERATION_INFO.BEID = H.BEID\n"
            "left join public.basedata_organization org on org.code = H.code;"
        ),
        path,
    )
    text = replace_once(
        text,
        "    room_entered_at, oper_started_at, oper_completed_at, room_exited_at,\n",
        "    room_entered_at, oper_started_at, oper_completed_at, room_exited_at, record_date,\n",
        path,
    )
    text = replace_once(
        text,
        "    temp_oper_room_qctag_rec.room_exited_at,\n",
        "    temp_oper_room_qctag_rec.room_exited_at,\n    temp_oper_room_qctag_rec.record_date,\n",
        path,
    )
    path.write_text(text, encoding="utf-8")


def patch_oper_exec(path: Path) -> None:
    text = path.read_text(encoding="utf-8")

    # Table definitions and explicit insert column lists.
    text = replace_once(
        text,
        "    surg_count smallint,\n",
        "    surg_count smallint,\n    oper_dur_min numeric,\n    preop_prep_dur_min numeric,\n",
        path,
    )
    text = replace_all(
        text,
        "    surg_count,\n",
        "    surg_count,\n    oper_dur_min,\n    preop_prep_dur_min,\n",
        path,
        minimum=2,
    )
    text = replace_once(
        text,
        "    S.PCS as SURG_COUNT,\n",
        (
            "    S.PCS as SURG_COUNT,\n"
            "    CASE\n"
            "    WHEN R.OPERSTARTTIME ~ '^\\d{4}-\\d{2}-\\d{2}\\s+\\d{2}:\\d{2}:\\d{2}$'\n"
            "      AND R.OPERENDTIME ~ '^\\d{4}-\\d{2}-\\d{2}\\s+\\d{2}:\\d{2}:\\d{2}$'\n"
            "    THEN ROUND(EXTRACT(EPOCH FROM (R.OPERENDTIME::timestamp - R.OPERSTARTTIME::timestamp)) / 60.0, 2)\n"
            "    ELSE NULL END as OPER_DUR_MIN,\n"
            "    CASE\n"
            "    WHEN TH_BUSI_OPERATION_INFO.CREATETIME ~ '^\\d{4}-\\d{2}-\\d{2}\\s+\\d{2}:\\d{2}:\\d{2}$'\n"
            "      AND R.OPERSTARTTIME ~ '^\\d{4}-\\d{2}-\\d{2}\\s+\\d{2}:\\d{2}:\\d{2}$'\n"
            "    THEN ROUND(EXTRACT(EPOCH FROM (R.OPERSTARTTIME::timestamp - TH_BUSI_OPERATION_INFO.CREATETIME::timestamp)) / 60.0, 2)\n"
            "    ELSE NULL END as PREOP_PREP_DUR_MIN,\n"
        ),
        path,
    )
    text = replace_once(
        text,
        "    f.surg_count AS surg_count,\n",
        "    f.surg_count AS surg_count,\n    f.oper_dur_min AS oper_dur_min,\n    f.preop_prep_dur_min AS preop_prep_dur_min,\n",
        path,
    )

    text = replace_once(
        text,
        "    surgical_incision_level_name varchar(128),\n",
        (
            "    surgical_incision_level_name varchar(128),\n"
            "    organ_type_code varchar(64),\n"
            "    organ_type_no varchar(64),\n"
            "    organ_type_name varchar(128),\n"
            "    donation_id varchar(64),\n"
            "    don_organ_id varchar(64),\n"
        ),
        path,
    )
    text = replace_all(
        text,
        "    surgical_incision_level_name,\n",
        (
            "    surgical_incision_level_name,\n"
            "    organ_type_code,\n"
            "    organ_type_no,\n"
            "    organ_type_name,\n"
            "    donation_id,\n"
            "    don_organ_id,\n"
        ),
        path,
        minimum=2,
    )
    text = replace_once(
        text,
        "    qkdj.CODENAME as SURGICAL_INCISION_LEVEL_NAME,\n",
        (
            "    qkdj.CODENAME as SURGICAL_INCISION_LEVEL_NAME,\n"
            "    CAST(NULL AS varchar) as ORGAN_TYPE_CODE,\n"
            "    CAST(NULL AS varchar) as ORGAN_TYPE_NO,\n"
            "    CAST(NULL AS varchar) as ORGAN_TYPE_NAME,\n"
            "    CAST(NULL AS varchar) as DONATION_ID,\n"
            "    CAST(NULL AS varchar) as DON_ORGAN_ID,\n"
        ),
        path,
    )
    text = replace_once(
        text,
        "    f.surgical_incision_level_name AS surgical_incision_level_name,\n",
        (
            "    f.surgical_incision_level_name AS surgical_incision_level_name,\n"
            "    f.organ_type_code AS organ_type_code,\n"
            "    f.organ_type_no AS organ_type_no,\n"
            "    f.organ_type_name AS organ_type_name,\n"
            "    f.donation_id AS donation_id,\n"
            "    f.don_organ_id AS don_organ_id,\n"
        ),
        path,
    )

    flag_col_defs = {
        "    anes_surg_cancel_flag varchar(8),\n": (
            "    anes_surg_cancel_flag varchar(8),\n"
            "    oper_sched_flag varchar(8),\n"
            "    day_oper_flag varchar(8),\n"
        ),
        "    delay_finish_oper_flag varchar(8),\n": (
            "    delay_finish_oper_flag varchar(8),\n"
            "    incis_c1_surg_flag varchar(8),\n"
            "    incis_c2_surg_flag varchar(8),\n"
        ),
        "    oper_l4_flag varchar(8),\n": "    oper_l4_flag varchar(8),\n    general_anes_flag varchar(8),\n",
        "    plan_icu_flag varchar(8),\n": (
            "    plan_icu_flag varchar(8),\n"
            "    major_compl_flag varchar(8),\n"
            "    intraop_dev_ae_flag varchar(8),\n"
            "    airt_surg_flag varchar(8),\n"
            "    airt_conv_flag varchar(8),\n"
        ),
        "    spinal_comp_72h_flag varchar(8),\n": (
            "    spinal_comp_72h_flag varchar(8),\n"
            "    organ_txpl_oper_flag varchar(8),\n"
            "    dbd_donor_flag varchar(8),\n"
            "    dcd_donor_flag varchar(8),\n"
            "    dbcd_donor_flag varchar(8),\n"
            "    pnf_flag varchar(8),\n"
            "    dgf_flag varchar(8),\n"
        ),
    }
    for old, new in flag_col_defs.items():
        text = replace_once(text, old, new, path)

    flag_cols = {
        "    anes_surg_cancel_flag,\n": (
            "    anes_surg_cancel_flag,\n"
            "    oper_sched_flag,\n"
            "    day_oper_flag,\n"
        ),
        "    delay_finish_oper_flag,\n": (
            "    delay_finish_oper_flag,\n"
            "    incis_c1_surg_flag,\n"
            "    incis_c2_surg_flag,\n"
        ),
        "    oper_l4_flag,\n": "    oper_l4_flag,\n    general_anes_flag,\n",
        "    plan_icu_flag,\n": (
            "    plan_icu_flag,\n"
            "    major_compl_flag,\n"
            "    intraop_dev_ae_flag,\n"
            "    airt_surg_flag,\n"
            "    airt_conv_flag,\n"
        ),
        "    spinal_comp_72h_flag,\n": (
            "    spinal_comp_72h_flag,\n"
            "    organ_txpl_oper_flag,\n"
            "    dbd_donor_flag,\n"
            "    dcd_donor_flag,\n"
            "    dbcd_donor_flag,\n"
            "    pnf_flag,\n"
            "    dgf_flag,\n"
        ),
    }
    for old, new in flag_cols.items():
        text = replace_all(text, old, new, path, minimum=2)

    flag_exprs = {
        "    case when TH_BUSI_OPERATION_INFO.STATE = '08' and R.ANAESSTARTTIME is not null then '98175' else '98176' end as ANES_SURG_CANCEL_FLAG,\n": (
            "    case when TH_BUSI_OPERATION_INFO.STATE = '08' and R.ANAESSTARTTIME is not null then '98175' else '98176' end as ANES_SURG_CANCEL_FLAG,\n"
            "    case when COALESCE(TH_BUSI_OPERATION_INFO.EMERGENCY::text, '') <> '1'\n"
            "      and COALESCE(sslx.CODENAME, '') !~ '急诊' then '98175' else '98176' end as OPER_SCHED_FLAG,\n"
            "    case when COALESCE(TH_BUSI_OPERATION_INFO.OPERSOURCE::text, '') = '2'\n"
            "      or (\n"
            "        COALESCE(TH_BUSI_OPERATION_INFO.OPERSOURCE::text, '') not in ('', '0', '1')\n"
            "        and COALESCE(TH_BUSI_OPERATION_INFO.EMERGENCY::text, '') <> '1'\n"
            "      )\n"
            "    then '98175' else '98176' end as DAY_OPER_FLAG,\n"
        ),
        "    '' as DELAY_FINISH_OPER_FLAG,\n": (
            "    case when COALESCE(S.ISOVERTIMEWORK::text, '') = '1' then '98175' else '98176' end as DELAY_FINISH_OPER_FLAG,\n"
            "    case when COALESCE(TH_BUSI_OPERATION_INFO.CUTLEVEL::text, '') = '1'\n"
            "      then '98175' else '98176'\n"
            "    end as INCIS_C1_SURG_FLAG,\n"
            "    case when COALESCE(TH_BUSI_OPERATION_INFO.CUTLEVEL::text, '') = '2'\n"
            "      then '98175' else '98176'\n"
            "    end as INCIS_C2_SURG_FLAG,\n"
        ),
        "    case TH_BUSI_OPERATION_INFO.OPTLEVEL when '4' then '98175' else '98176' end as OPER_L4_FLAG,\n": (
            "    case TH_BUSI_OPERATION_INFO.OPTLEVEL when '4' then '98175' else '98176' end as OPER_L4_FLAG,\n"
            "    case when COALESCE(R.ANAESTYPE::text, '') ~ '全麻'\n"
            "      or COALESCE(TH_BUSI_OPERATION_INFO.DESIGNEDANAESMETHODNAME, '') ~ '全麻'\n"
            "      or COALESCE(TH_BUSI_OPERATION_INFO.ISLOCALANAES::text, '') = '0'\n"
            "    then '98175' else '98176' end as GENERAL_ANES_FLAG,\n"
        ),
        "    case C.TRANS_TO_ICU_UNPLND when '1' then '98175' else '98176' end as PLAN_ICU_FLAG,\n": (
            "    case C.TRANS_TO_ICU_UNPLND when '1' then '98175' else '98176' end as PLAN_ICU_FLAG,\n"
            "    case when COALESCE(C.IS_COMPLICATION::text, '') = '1'\n"
            "      or COALESCE(C.DEATH_AFTER_OPER::text, '') = '1'\n"
            "      or COALESCE(C.TRANS_TO_ICU_UNPLND::text, '') = '1'\n"
            "    then '98175' else '98176' end as MAJOR_COMPL_FLAG,\n"
            f"    {NO} as INTRAOP_DEV_AE_FLAG,\n"
            f"    {NO} as AIRT_SURG_FLAG,\n"
            f"    {NO} as AIRT_CONV_FLAG,\n"
        ),
        "    '' as SPINAL_COMP_72H_FLAG,\n": (
            "    case when COALESCE(C.NEU_COMP_INTRASPIN_ANES::text, '') = '1'\n"
            "      or COALESCE(C.NEU_COMP_REGIONAL_ANES::text, '') = '1'\n"
            "    then '98175' else '98176' end as SPINAL_COMP_72H_FLAG,\n"
            f"    {NO} as ORGAN_TXPL_OPER_FLAG,\n"
            f"    {NO} as DBD_DONOR_FLAG,\n"
            f"    {NO} as DCD_DONOR_FLAG,\n"
            f"    {NO} as DBCD_DONOR_FLAG,\n"
            f"    {NO} as PNF_FLAG,\n"
            f"    {NO} as DGF_FLAG,\n"
        ),
    }
    for old, new in flag_exprs.items():
        text = replace_once(text, old, new, path)

    # Replace old empty standards with concrete, modifiable output rules.
    replacements = {
        "    '' as MAJOR_OPER_FLAG,": "    case when TH_BUSI_OPERATION_INFO.OPTLEVEL in ('3', '4') then '98175' else '98176' end as MAJOR_OPER_FLAG,",
        "    '' as MINI_OPER_FLAG,": "    case when COALESCE(TH_BUSI_OPERATION_INFO.DESIGNEDOPTNAME, '') ~ '(微创|腔镜|腹腔镜|胸腔镜|介入)' then '98175' else '98176' end as MINI_OPER_FLAG,",
        "    '' as CLINIC_PATH_FLAG,": f"    {NO} as CLINIC_PATH_FLAG,",
        "    '' as PLAN_REOP_FLAG,": f"    {NO} as PLAN_REOP_FLAG,",
        "    '' as OPER_SUCCESS_FLAG,": "    case when TH_BUSI_OPERATION_INFO.STATE <> '08' and COALESCE(C.DEATH_AFTER_OPER::text, '') <> '1' then '98175' else '98176' end as OPER_SUCCESS_FLAG,",
        "    '' as BLOOD_PREP_FLAG,": "    case when COALESCE(C.ALLOGNEIC_BLOOD_TRANSFUSION::text, '') = '1' or COALESCE(C.BLOOD_TRANSFUSION_400::text, '') = '1' then '98175' else '98176' end as BLOOD_PREP_FLAG,",
        "    '' as USE_ANTI_FLAG,": "    case when COALESCE(C.PREOPR_ANTIBIO_USE::text, '') = '1' then '98175' else '98176' end as USE_ANTI_FLAG,",
        "    '' as INFECT_FLAG,": "    case when TRIM(COALESCE(TH_BUSI_OPERATION_INFO.INFECTDIAGNOSE::text, '')) <> '' then '98175' else '98176' end as INFECT_FLAG,",
        "    '' as CVP_COMP_FLAG,": "    case when COALESCE(C.SEVERE_COMP_CENT_VENPNC::text, '') = '1' or COALESCE(C.VENIPUNCTURE_IN_OPER::text, '') = '1' then '98175' else '98176' end as CVP_COMP_FLAG,",
        "    '${HOSPITAL_SOID}' as HOSP_SCOPE_SOID,": "    org.id as HOSP_SCOPE_SOID,",
        "    COALESCE(${YQDM_5XSM}, '${HOSPITAL_SOID}') as HOSPITAL_SOID,": "    org.id as HOSPITAL_SOID,",
        "    '${HOSPITAL_SOID}' AS hosp_scope_soid,": "    org.id AS hosp_scope_soid,",
    }
    for old, new in replacements.items():
        text = replace_once(text, old, new, path)

    text = replace_once(
        text,
        "LEFT JOIN ods_wn_sm.TH_BASIC_SYS_ENTY H ON A.BEID = H.BEID\nWHERE A.lake_modified_at >= ${TIMESTAMP}",
        (
            "LEFT JOIN ods_wn_sm.TH_BASIC_SYS_ENTY H ON A.BEID = H.BEID\n"
            "LEFT JOIN public.basedata_organization org ON org.code = H.code\n"
            "WHERE A.lake_modified_at >= ${TIMESTAMP}"
        ),
        path,
    )
    text = replace_once(
        text,
        "left join ods_wn_sm.TH_BASIC_SYS_ENTY H on TH_BUSI_OPERATION_INFO.BEID = H.BEID\n",
        (
            "left join ods_wn_sm.TH_BASIC_SYS_ENTY H on TH_BUSI_OPERATION_INFO.BEID = H.BEID\n"
            "left join public.basedata_organization org on org.code = H.code\n"
        ),
        path,
    )

    f_cols = {
        "    f.anes_surg_cancel_flag AS anes_surg_cancel_flag,\n": (
            "    f.anes_surg_cancel_flag AS anes_surg_cancel_flag,\n"
            "    f.oper_sched_flag AS oper_sched_flag,\n"
            "    f.day_oper_flag AS day_oper_flag,\n"
        ),
        "    f.delay_finish_oper_flag AS delay_finish_oper_flag,\n": (
            "    f.delay_finish_oper_flag AS delay_finish_oper_flag,\n"
            "    f.incis_c1_surg_flag AS incis_c1_surg_flag,\n"
            "    f.incis_c2_surg_flag AS incis_c2_surg_flag,\n"
        ),
        "    f.oper_l4_flag AS oper_l4_flag,\n": "    f.oper_l4_flag AS oper_l4_flag,\n    f.general_anes_flag AS general_anes_flag,\n",
        "    f.plan_icu_flag AS plan_icu_flag,\n": (
            "    f.plan_icu_flag AS plan_icu_flag,\n"
            "    f.major_compl_flag AS major_compl_flag,\n"
            "    f.intraop_dev_ae_flag AS intraop_dev_ae_flag,\n"
            "    f.airt_surg_flag AS airt_surg_flag,\n"
            "    f.airt_conv_flag AS airt_conv_flag,\n"
        ),
        "    f.spinal_comp_72h_flag AS spinal_comp_72h_flag,\n": (
            "    f.spinal_comp_72h_flag AS spinal_comp_72h_flag,\n"
            "    f.organ_txpl_oper_flag AS organ_txpl_oper_flag,\n"
            "    f.dbd_donor_flag AS dbd_donor_flag,\n"
            "    f.dcd_donor_flag AS dcd_donor_flag,\n"
            "    f.dbcd_donor_flag AS dbcd_donor_flag,\n"
            "    f.pnf_flag AS pnf_flag,\n"
            "    f.dgf_flag AS dgf_flag,\n"
        ),
    }
    for old, new in f_cols.items():
        text = replace_once(text, old, new, path)

    path.write_text(text, encoding="utf-8")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--sql-dir", default="runs/麻醉专业质控_副本_sql_export")
    parser.add_argument("--report-dir", default="runs/hdw_sql_validation")
    args = parser.parse_args()

    root = Path(args.sql_dir)
    patch_anes_exec(root / "ANES_EXEC_QCTAG_RPT_副本.sql")
    patch_oper_exec(root / "OPER_EXEC_QCTAG_RPT_副本.sql")
    patch_oper_room(root / "OPER_ROOM_QCTAG_REC_副本.sql")
    patch_outp(root / "OUTP_QCTAG_OPER_REC_副本.sql")

    report_dir = Path(args.report_dir)
    report_dir.mkdir(parents=True, exist_ok=True)
    payload = {
        "generated_at": datetime.now().isoformat(timespec="seconds"),
        "sql_dir": str(root),
        "standard": "flag 统一使用 98175=是/纳入、98176=否/不纳入；有结构化来源字段优先，无法从现有知识库确认的字段先按保守否值输出并登记待补知识。",
        "unresolved_standards": UNRESOLVED_STANDARDS,
    }
    (report_dir / "flag_logic_repair_notes.json").write_text(
        json.dumps(payload, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )


if __name__ == "__main__":
    main()
