"""校验 Restish 登录结果、注入 Integration 认证并清理敏感临时文件。"""

import json
from pathlib import Path
import sys


PRIVATE = Path(__file__).resolve().parents[1] / "private"
EXPECTED_ORG = "490029647110144"
EXPECTED_USER = "winningAdmin"


def main():
    name = sys.argv[1] if len(sys.argv) > 1 else "B02-login"
    org_id = sys.argv[2] if len(sys.argv) > 2 else EXPECTED_ORG
    evidence = PRIVATE / "evidence"
    response_path = evidence / f"{name}.stdout.bin"
    response = json.loads(response_path.read_bytes())
    data = response.get("data")
    token = data.get("portal_accessToken") if isinstance(data, dict) else None
    if response.get("success") is not True or not isinstance(token, str) or not token:
        raise RuntimeError("登录业务校验失败；不写入 Integration 认证")

    config_path = PRIVATE / "config.json"
    config = json.loads(config_path.read_text(encoding="utf-8"))
    profile = config["apis"]["df-integration"]["profiles"]["dev"]
    profile["headers"] = [
        f"Authorization: datafactory@{token}",
        f"Accept-system-org: {org_id}",
    ]
    config_path.write_text(json.dumps(config, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    # 留存可审计但不含 Token、密文的数据字段清单和业务结果。
    sanitized = {
        "success": True,
        "userId": EXPECTED_USER,
        "orgId": org_id,
        "tokenPresent": True,
        "dataKeys": sorted(data.keys()),
    }
    (evidence / f"{name}.sanitized.json").write_text(
        json.dumps(sanitized, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    response_path.unlink()
    (PRIVATE / "login-request.json").unlink(missing_ok=True)
    print("B02 业务登录成功；Integration 已配置同 Token 和机构；临时敏感文件已删除。")
    print("响应 data 字段：" + ", ".join(sorted(data.keys())))


if __name__ == "__main__":
    main()
