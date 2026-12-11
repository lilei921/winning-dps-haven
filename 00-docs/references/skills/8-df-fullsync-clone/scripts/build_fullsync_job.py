"""
生成 DataFactory 整库同步作业（etlType=2 / MovingInventory）的 job_save payload。

用途：
- 新建：只传任务名和增量条件，脚本生成 operateType=ADD 的任务。
- 更新已有任务：传 --job-id 和 --task-ids / --table-ids，脚本生成 operateType=EDIT 并保留原 id/tableId。

注意：所有 ID 在 JSON 中必须是字符串，避免大整数精度丢失。
"""

import argparse
import json
from pathlib import Path


def parse_csv(value):
    """把逗号分隔的字符串切成列表，去掉空白。"""
    if not value:
        return []
    return [x.strip() for x in value.split(",") if x.strip()]


def parse_where(value):
    """
    增量条件列表，用 | 分隔，每个任务的增量条件与表名顺序对应。
    也可以用 --where-file 传一个每行一条条件的文件（适合含特殊字符的场景）。
    """
    if not value:
        return []
    return [x.strip() for x in value.split("|") if x.strip()]


def build(args):
    names = parse_csv(args.task_names)
    task_ids = parse_csv(args.task_ids)
    table_ids = parse_csv(args.table_ids)
    wheres = parse_where(args.where)

    if args.where_file:
        wheres = [
            line.rstrip("\n")
            for line in Path(args.where_file).read_text(encoding="utf-8").splitlines()
            if line.strip()
        ]

    if not names:
        raise SystemExit("必须提供 --task-names")

    if len(wheres) not in (0, len(names)):
        raise SystemExit(
            f"增量条件数量 {len(wheres)} 与任务数量 {len(names)} 不一致"
        )

    updating = bool(args.job_id)
    if updating:
        if len(task_ids) != len(names) or len(table_ids) != len(names):
            raise SystemExit(
                "更新模式必须提供与 --task-names 等长的 --task-ids 和 --table-ids"
            )

    tasks = []
    for i, name in enumerate(names):
        table_name = name.upper()  # 源端元数据是大写，页面展示依赖大写
        task = {
            "taskName": table_name,
            "tableName": table_name,
            "schemaName": args.target_schema,
            "sourceDatasourceId": args.source_ds,
            "targetDatasourceId": args.target_ds,
            "taskType": "MovingInventory",
            "operateType": "EDIT" if updating else "ADD",
            "qualityRule": 1,
            "useJson": 0,
            "whereString": wheres[i] if wheres else "",
            "topicId": args.topic,
            "productId": args.product,
            "releaseState": "OFFLINE",
            "isPublished": 0,
            "isDel": 0,
            "scheduleTasks": [],
        }
        if updating:
            # 保留原 id / tableId，否则服务端会当成新任务
            task["id"] = task_ids[i]
            task["tableId"] = table_ids[i]
            task["orgId"] = args.org
            task["jobId"] = args.job_id
            task["createTime"] = args.create_time
            task["updateTime"] = args.create_time
        tasks.append(task)

    job = {
        "jobName": args.name,
        "orgId": args.org,
        "topicId": args.topic,
        "productId": args.product,
        "sourceDatasourceId": args.source_ds,
        "sourceSchemaName": args.source_schema,
        "targetDatasourceId": args.target_ds,
        "targetSchemaName": args.target_schema,
        "etlType": 2,
        "releaseState": "OFFLINE",
        "isPublished": 0,
        "isDel": 0,
        "scheduleJobs": [],
        "executionModes": [],
        "tasks": tasks,
    }

    if updating:
        job["id"] = args.job_id
        job["createTime"] = args.create_time

    return job


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--job-id", help="更新模式：已有作业 ID；不传则新建")
    parser.add_argument("--name", required=True, help="作业名称")
    parser.add_argument("--org", default="1", help="机构 ID")
    parser.add_argument("--topic", required=True, help="主题 ID")
    parser.add_argument("--product", required=True, help="产品 ID")
    parser.add_argument("--source-ds", required=True, help="源数据源 ID")
    parser.add_argument("--source-schema", required=True, help="源 schema（如 WINDBA）")
    parser.add_argument("--target-ds", required=True, help="目标数据源 ID")
    parser.add_argument("--target-schema", required=True, help="目标 schema（如 ods_win60）")
    parser.add_argument("--task-names", required=True, help="表名列表，逗号分隔")
    parser.add_argument("--task-ids", help="更新模式：任务 ID 列表，逗号分隔")
    parser.add_argument("--table-ids", help="更新模式：表 ID 列表，逗号分隔")
    parser.add_argument("--create-time", help="更新模式：原 createTime")
    parser.add_argument("--where", help="增量条件列表，用 | 分隔，与表名顺序对应")
    parser.add_argument("--where-file", help="增量条件文件，每行一条，与表名顺序对应")
    parser.add_argument("--out", required=True, help="输出 JSON 文件路径")
    args = parser.parse_args()

    job = build(args)
    path = Path(args.out)
    path.write_text(
        json.dumps(job, ensure_ascii=False, separators=(",", ":")),
        encoding="utf-8",
    )
    print(f"wrote {path} ({len(job['tasks'])} tasks, mode={'EDIT' if args.job_id else 'ADD'})")


if __name__ == "__main__":
    main()
