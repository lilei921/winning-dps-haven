"""生成 DF 真实接口 POC 的本地最小契约，不修改产品原始快照。"""

import copy
import json
from pathlib import Path


ROOT = Path(__file__).resolve().parents[4]
PRIVATE = Path(__file__).resolve().parents[1] / "private"
OPERATIONS = {
    "/api/v1/job/pageEtlJob": "pageEtlJob",
    "/api/v1/job/getJobDetail": "getJobDetail",
    "/api/v1/task/getTaskDetails": "getTaskDetails",
    "/api/v1/task/getTaskDetail": "getTaskDetail",
    "/api/v1/job/saveJob": "saveJob",
    "/api/v1/task/saveTaskDf": "saveTaskDf",
}


def frame_contract():
    """按已验证的 Frame 网关路由生成仅含认证操作的本地契约。"""
    properties = {
        "userId": {"type": "string"},
        "orgId": {"type": "string"},
        "password": {"type": "string", "description": "Frontend encrypted password"},
    }
    paths = {}
    for path, operation_id, fields in (
        ("/portal/login/getHospitalInfo", "getHospitalInfo", ("userId",)),
        ("/portal/login/userLogin", "userLogin", ("userId", "orgId", "password")),
    ):
        paths[path] = {
            "post": {
                "operationId": operation_id,
                "security": [],
                "requestBody": {
                    "required": True,
                    "content": {
                        "application/json": {
                            "schema": {
                                "type": "object",
                                "properties": {key: properties[key] for key in fields},
                            }
                        }
                    },
                },
                "responses": {
                    "200": {
                        "description": "DF business response",
                        "content": {"application/json": {"schema": {"type": "object"}}},
                    }
                },
            }
        }
    return {
        "openapi": "3.0.3",
        "info": {"title": "DF Frame auth POC", "version": "1.0"},
        "servers": [{"url": "/portalService"}],
        "paths": paths,
    }


def integration_contract():
    """保留原 DTO 和参数，仅投影六个操作并修正本轮网关前缀。"""
    source_path = ROOT / "08-knowledge/df/integration-openapi/openapi/openapi.json"
    source = json.loads(source_path.read_text(encoding="utf-8"))
    result = copy.deepcopy(source)
    result["servers"] = [{"url": "/dataintegration"}]
    result["paths"] = {}
    for path, operation_id in OPERATIONS.items():
        path_item = copy.deepcopy(source["paths"][path])
        path_item.pop("servers", None)
        post = path_item["post"]
        if post.get("operationId") != operation_id:
            raise ValueError(f"operationId 不匹配: {path}")
        post.pop("servers", None)
        result["paths"][path] = path_item
    return result


def main():
    PRIVATE.mkdir(exist_ok=True)
    outputs = {
        "frame-auth.openapi.json": frame_contract(),
        "integration-poc.openapi.json": integration_contract(),
    }
    for name, contract in outputs.items():
        target = PRIVATE / name
        target.write_text(json.dumps(contract, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        print(f"已生成 {target}；操作数: {sum(len(item) for item in contract['paths'].values())}")


if __name__ == "__main__":
    main()
