"""医院适配配置查询（P2-05）。"""

from __future__ import annotations

import json
from http import HTTPStatus
from pathlib import Path

from app.application.hospital_profile import PROFILE_FILENAME, HospitalProfile, HospitalProfileError


def handle_profile_get(handler, config_path):
    path = Path(config_path).parent / PROFILE_FILENAME
    if not path.is_file():
        return handler.send_json({"data": HospitalProfile().to_dict(), "exists": False, "path": str(path)})
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
        profile = HospitalProfile.from_dict(data)
    except (OSError, ValueError, HospitalProfileError) as exc:
        return handler.send_json({"error": f"医院配置无法解析: {exc}", "path": str(path)}, status=HTTPStatus.BAD_REQUEST)
    return handler.send_json({"data": profile.to_dict(), "exists": True, "path": str(path)})
