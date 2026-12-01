#!/usr/bin/env python3
"""修复WINEX-ODS定时同步作业中ACCOUNT转换的连线问题"""
import os
import json
import requests

BASE_URL = "http://172.17.1.96:8888"
DF_TOKEN = os.environ.get("DF_TOKEN", "")
DF_TOKEY = os.environ.get("DF_TOKEY", "datafactory")
DF_ACCEPT_SYSTEM_ORG = os.environ.get("DF_ACCEPT_SYSTEM_ORG", "1")

headers = {
    "Content-Type": "application/json",
    "X-LOCALE": "zh_CN",
    "Authorization": f"{DF_TOKEY}@{DF_TOKEN}",
    "Accept-system-org": DF_ACCEPT_SYSTEM_ORG
}

JOB_ID = "501918867578124291"

# 获取作业详情
resp = requests.get(f"{BASE_URL}/dataIntegration/api/v1/dfDiJob/get/{JOB_ID}", headers=headers)
job_data = resp.json()["data"]

print("=== 作业信息 ===")
print(f"jobName: {job_data['jobName']}")
print(f"jobType: {job_data['jobType']}")

json_detail = json.loads(job_data["jsonDetail"])

print("\n=== 当前节点 ===")
for step in json_detail["steps"]:
    name = step.get("data", {}).get("name", step.get("label", "unknown"))
    print(f"  {step['id']}: {name}")

print("\n=== 当前连线 ===")
for hop in json_detail["hops"]:
    src = hop["source"]["cell"]
    tgt = hop["target"]["cell"]
    # 查找节点名称
    src_name = next((s.get("data", {}).get("name", s.get("label", src)) for s in json_detail["steps"] if s["id"] == src), src)
    tgt_name = next((s.get("data", {}).get("name", s.get("label", tgt)) for s in json_detail["steps"] if s["id"] == tgt), tgt)
    print(f"  {hop['id']}: {src_name} -> {tgt_name}")

# 关键节点ID
START_ID = "3ec74a28-bca5-4c19-96c4-1cbf77689e41"
START_RIGHT_PORT = "26552cce-ea98-4bff-9c33-9234c5f30054"
ACCOUNT_ID = "b44f0f9e-e383-4eaa-ab61-fb1b2ed0ad25"
ACCOUNT_LEFT_PORT = "f4c5b7e1-db59-40c0-a602-76c4637ee4d2"
MEDICINE_ID = "08d8851e-76ff-4a6d-93ae-4efff1003e0b"

# 要删除的错误连线ID (medicine -> ACCOUNT)
WRONG_HOP_ID = "340f34dd-8a48-44f6-a0b6-d9811570a3d5"

print("\n=== 执行修复 ===")
print(f"  删除错误连线: {WRONG_HOP_ID}")

# 删除错误连线
original_hops_count = len(json_detail["hops"])
json_detail["hops"] = [hop for hop in json_detail["hops"] if hop["id"] != WRONG_HOP_ID]
print(f"  原始连线数: {original_hops_count}, 删除后: {len(json_detail['hops'])}")

# 添加正确连线: 开始 -> ACCOUNT
new_hop = {
    "shape": "edge",
    "attrs": {
        "line": {
            "stroke": "#A2B1C3",
            "targetMarker": {
                "name": "block",
                "width": 12,
                "height": 8
            }
        }
    },
    "id": "link_start_to_account_001",
    "zIndex": 4,
    "source": {
        "cell": START_ID,
        "port": START_RIGHT_PORT
    },
    "target": {
        "cell": ACCOUNT_ID,
        "port": ACCOUNT_LEFT_PORT
    }
}
json_detail["hops"].append(new_hop)
print(f"  添加正确连线: 开始 -> ACCOUNT定时同步")

print("\n=== 修复后连线 ===")
for hop in json_detail["hops"]:
    src = hop["source"]["cell"]
    tgt = hop["target"]["cell"]
    src_name = next((s.get("data", {}).get("name", s.get("label", src)) for s in json_detail["steps"] if s["id"] == src), src)
    tgt_name = next((s.get("data", {}).get("name", s.get("label", tgt)) for s in json_detail["steps"] if s["id"] == tgt), tgt)
    print(f"  {src_name} -> {tgt_name}")

# 保存修复后的payload
payload = {
    "id": JOB_ID,
    "jobName": job_data["jobName"],
    "jobType": job_data["jobType"],
    "jobGroupId": job_data["jobGroupId"],
    "orgId": job_data["orgId"],
    "isDel": job_data["isDel"],
    "isEnable": job_data["isEnable"],
    "jsonDetail": json.dumps(json_detail, ensure_ascii=False),
    "jobExtra": job_data["jobExtra"],
    "createBy": None,
    "createTime": None,
    "updateBy": None,
    "updateTime": None,
    "jobDesc": job_data.get("jobDesc"),
    "remark": job_data.get("remark")
}

output_file = os.path.join(os.path.dirname(__file__), "..", "payload_fix_account_hop.json")
with open(output_file, "w", encoding="utf-8") as f:
    json.dump(payload, f, ensure_ascii=False, indent=2)

print(f"\n=== Payload已保存到 {output_file} ===")
print("\n下一步: 使用 dry-run 检查修复后的payload")
print("  python scripts/df_job_client.py save --payload payload_fix_account_hop.json")