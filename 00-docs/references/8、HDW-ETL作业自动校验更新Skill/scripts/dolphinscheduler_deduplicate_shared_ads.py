#!/usr/bin/env python3
from __future__ import annotations

import argparse
import datetime as dt
import json
from pathlib import Path
from typing import Any

from dolphinscheduler_deduplicate_shared_dws import candidate_workflow_names, fetch_detail
from dolphinscheduler_move_common_ads_to_public import remove_ads_from_detail
from dolphinscheduler_move_common_dws_to_public import workflow_payload
from dolphinscheduler_odr_runner import DolphinSchedulerClient, load_config
from dolphinscheduler_prune_odr_workflow import DEFAULT_WORKFLOW_NAME, write_json
from dolphinscheduler_split_odr_workflow_by_profession import update_workflow


ROOT = Path(__file__).resolve().parents[1]


KEEP_RULES = {
    "ads_bld_transfusion_d": "质量指标_口径前置_临床用血",
    "ads_crv_report_d": "质量指标_口径前置_医疗质量安全核心制度专业",
    "ads_drgs_busi_ana_d": "质量指标_口径前置_资源配置与运行",
    "ads_et_resus_d": "质量指标_口径前置_急诊医学",
    "ads_icu_pat_d": "质量指标_口径前置_重症医学",
    "ads_inp_discharge_qc_d": "质量指标_口径前置_医疗质量安全核心制度专业",
    "ads_inp_phm_d": "质量指标_口径前置_药事管理",
    "ads_medtech_lis_qc_sample_d": "质量指标_口径前置_临床检验",
    "ads_mr_record_d": "质量指标_口径前置_医疗质量安全核心制度专业",
    "ads_oper_plst_surg_d": "质量指标_口径前置_整形美容",
    "ads_thr_hdt_trt_d": "质量指标_口径前置_肾病专业",
}


def main() -> int:
    parser = argparse.ArgumentParser(description="Keep duplicate shared ADS in only one split workflow by table-name meaning")
    parser.add_argument("--config", default=str(ROOT / "config" / "dolphinscheduler_config.json"))
    parser.add_argument("--out-dir", default="")
    parser.add_argument("--execute", action="store_true")
    args = parser.parse_args()

    stamp = dt.datetime.now().strftime("%Y%m%d_%H%M%S")
    out_dir = Path(args.out_dir) if args.out_dir else ROOT / "runs" / f"dolphinscheduler_deduplicate_shared_ads_{stamp}"
    client = DolphinSchedulerClient(load_config(args.config))
    client.login()
    project_code = client.ensure_project_code()
    workflow_names = candidate_workflow_names(project_code, client, DEFAULT_WORKFLOW_NAME + "_")

    workflow_details: dict[str, tuple[str, dict[str, Any]]] = {}
    current_locations: dict[str, list[str]] = {ads: [] for ads in KEEP_RULES}
    for workflow_name in workflow_names:
        process_code, detail = fetch_detail(client, project_code, workflow_name)
        workflow_details[workflow_name] = (process_code, detail)
        for task in detail["taskDefinitionList"]:
            task_name = str(task.get("name", "")).lower()
            if task_name in KEEP_RULES:
                current_locations[task_name].append(workflow_name)

    workflow_remove_map: dict[str, set[str]] = {}
    for ads, keep_workflow in KEEP_RULES.items():
        for workflow_name in current_locations.get(ads, []):
            if workflow_name != keep_workflow:
                workflow_remove_map.setdefault(workflow_name, set()).add(ads)

    summaries: list[dict[str, Any]] = []
    results: list[dict[str, Any]] = []
    for workflow_name, remove_ads in sorted(workflow_remove_map.items()):
        process_code, detail = workflow_details[workflow_name]
        kept_tasks, relations, removed_names = remove_ads_from_detail(detail, remove_ads)
        payload = workflow_payload(detail, kept_tasks, relations)
        safe_name = workflow_name.replace("/", "_").replace("\\", "_")
        write_json(out_dir / "backups" / f"{safe_name}.json", detail)
        write_json(out_dir / "payloads" / f"{safe_name}.json", payload)
        summaries.append({
            "workflowName": workflow_name,
            "workflowCode": process_code,
            "removedAds": sorted(removed_names),
            "beforeTaskCount": len(detail["taskDefinitionList"]),
            "afterTaskCount": len(kept_tasks),
            "beforeRelationCount": len(detail["processTaskRelationList"]),
            "afterRelationCount": len(relations),
        })
        if args.execute:
            response = update_workflow(client, project_code, process_code, payload)
            failed = bool(isinstance(response, dict) and response.get("code") not in (0, "0", None))
            results.append({"workflowName": workflow_name, "failed": failed, "response": response})

    write_json(out_dir / "deduplicate_plan.json", {
        "dryRun": not args.execute,
        "keepRules": KEEP_RULES,
        "currentLocations": current_locations,
        "summary": summaries,
    })
    if args.execute:
        write_json(out_dir / "execute_results.json", results)

    print(json.dumps({
        "dryRun": not args.execute,
        "outDir": str(out_dir),
        "affectedWorkflowCount": len(summaries),
        "removedAdsReferences": sum(len(item["removedAds"]) for item in summaries),
        "updatedCount": len(results),
        "failedCount": sum(1 for item in results if item.get("failed")),
    }, ensure_ascii=False, indent=2))
    return 1 if any(item.get("failed") for item in results) else 0


if __name__ == "__main__":
    raise SystemExit(main())
