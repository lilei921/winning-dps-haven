#!/usr/bin/env python3
"""Small DataFactory job-design API client.

The script mirrors the request shape found in the DataFactory frontend bundle.
It is intentionally dry-run by default for save operations.
"""

from __future__ import annotations

import argparse
import getpass
import json
import os
from pathlib import Path
import shlex
import subprocess
import sys
import urllib.error
import urllib.request
from typing import Any


DEFAULT_BASE_URL = "http://172.17.1.96:8888"
DEFAULT_CONFIG_PATH = Path(__file__).resolve().parents[1] / "config" / "df_login_config.json"
DEFAULT_LOCALE = "zh_CN"
LOGIN_ENDPOINT = "/portalService/portal/login/userLogin"
HOSPITAL_INFO_ENDPOINT = "/portalService/portal/login/getHospitalInfo"
DATASOURCE_LIST_ENDPOINT = "/portalService/dfDiDatasource/list"
FRONTEND_AES_KEY = "Yv+A7casjhgCl9wzpb9AHzH/N1s7faCb"
FRONTEND_AES_IV = "5e8y6w45ju8w9jq8"


def normalize_locale(locale: str | None) -> str:
    return (locale or DEFAULT_LOCALE).replace("-", "_")


def build_headers(
    token: str,
    *,
    tokey: str = "datafactory",
    ticket: str | None = None,
    accept_system_org: str | None = None,
    locale: str = DEFAULT_LOCALE,
) -> dict[str, str]:
    headers = {
        "Content-Type": "application/json",
        "X-LOCALE": normalize_locale(locale),
        "Authorization": f"{tokey}@{token}",
    }
    if ticket:
        headers["ticket"] = ticket
    if accept_system_org:
        headers["Accept-system-org"] = accept_system_org
    return headers


def frontend_encrypt_password(password: str) -> str:
    """Encrypt a password the same way the DataFactory frontend does."""
    node_script = f"""
const crypto = require("crypto");
const key = Buffer.from({json.dumps(FRONTEND_AES_KEY)}, "utf8");
const iv = Buffer.from({json.dumps(FRONTEND_AES_IV)}, "utf8");
let input = "";
process.stdin.setEncoding("utf8");
process.stdin.on("data", chunk => input += chunk);
process.stdin.on("end", () => {{
  const cipher = crypto.createCipheriv("aes-256-cbc", key, iv);
  const encrypted = Buffer.concat([cipher.update(input, "utf8"), cipher.final()]);
  process.stdout.write(encrypted.toString("base64"));
}});
"""
    try:
        result = subprocess.run(
            ["node", "-e", node_script],
            input=password,
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            check=True,
        )
    except FileNotFoundError as exc:
        raise SystemExit("node is required to encrypt the DataFactory login password") from exc
    except subprocess.CalledProcessError as exc:
        raise SystemExit(f"password encryption failed: {exc.stderr.strip()}") from exc
    return result.stdout.strip()


def build_login_payload(
    *,
    user_id: str,
    password: str,
    org_id: str | int | None,
    password_is_encrypted: bool = False,
) -> dict[str, Any]:
    encrypted_password = password if password_is_encrypted else frontend_encrypt_password(password)
    return {
        "orgId": str(org_id) if org_id is not None else None,
        "password": encrypted_password,
        "userId": user_id,
    }


def build_hospital_info_payload(user_id: str) -> dict[str, str]:
    return {"userId": user_id}


def build_datasource_list_payload(page_num: int = 1, page_size: int = 200) -> dict[str, Any]:
    return {"pageNum": page_num, "pageSize": page_size}


def find_datasource_by_name(datasources: list[dict[str, Any]], name: str) -> dict[str, Any] | None:
    """Find a datasource by exact name match."""
    for ds in datasources:
        if ds.get("name") == name:
            return ds
    return None


def datasource_to_db_config(datasource: dict[str, Any], schema: str | None = None) -> dict[str, Any]:
    """Convert datasource record to db_config format used by batch transform."""
    return {
        "clusterId": str(datasource.get("clusterId", "1")),
        "dbId": str(datasource.get("datasourceId")),
        "dbName": datasource.get("dbName"),
        "dbType": datasource.get("type"),
        "schema": schema or datasource.get("dbName"),
        "schemaId": schema or datasource.get("dbName"),
        "ip": datasource.get("ip"),
        "port": datasource.get("port"),
    }


def build_job_list_payload(
    *,
    page_num: int,
    page_size: int,
    name_like: str | None = None,
) -> dict[str, Any]:
    return {
        "pageNum": page_num,
        "pageSize": page_size,
        "queryParams": {
            "F_isDel_eq": 0,
            "F_jobType_eq": "job",
            "F_parentId_isEmpty": None,
            "F_jobName_like": name_like or "",
            "ORDER_createTime_desc": "0",
        },
    }


def extract_login_auth_env(
    response: Any,
    *,
    org_id: str | int | None,
    tokey: str = "datafactory",
    locale: str = DEFAULT_LOCALE,
) -> dict[str, str]:
    data = response.get("data", response) if isinstance(response, dict) else {}
    if not isinstance(data, dict):
        raise SystemExit("login response did not include an object data payload")
    token = data.get("portal_accessToken") or data.get("accessToken") or data.get("token")
    if not token:
        raise SystemExit("login response did not include portal_accessToken")
    env = {
        "DF_TOKEN": str(token),
        "DF_TOKEY": tokey,
        "DF_LOCALE": normalize_locale(locale),
    }
    ticket = data.get("portal_jti") or data.get("ticket")
    if ticket:
        env["DF_TICKET"] = str(ticket)
    if org_id is not None:
        env["DF_ACCEPT_SYSTEM_ORG"] = str(org_id)
    return env


def format_shell_exports(env: dict[str, str]) -> str:
    return "\n".join(f"export {key}={shlex.quote(value)}" for key, value in env.items())


def load_login_config(path: str | os.PathLike[str] | None = None, *, required: bool = False) -> dict[str, Any]:
    config_path = Path(path) if path else DEFAULT_CONFIG_PATH
    if not config_path.exists():
        if required:
            raise SystemExit(f"login config not found: {config_path}")
        return {}
    try:
        with config_path.open("r", encoding="utf-8") as handle:
            config = json.load(handle)
    except json.JSONDecodeError as exc:
        raise SystemExit(f"invalid login config JSON: {config_path}: {exc}") from exc
    if not isinstance(config, dict):
        raise SystemExit(f"login config must be a JSON object: {config_path}")
    return config


def resolve_config_value(
    config: dict[str, Any],
    key: str,
    *,
    cli_value: Any = None,
    aliases: list[str] | None = None,
    default: Any = None,
    required: bool = False,
) -> Any:
    if cli_value not in (None, ""):
        return cli_value
    for candidate in [key, *(aliases or [])]:
        value = config.get(candidate)
        if value not in (None, ""):
            return value
    if default not in (None, ""):
        return default
    if required:
        raise SystemExit(f"missing required config value: {key}")
    return None


def resolve_base_url(args: argparse.Namespace, config: dict[str, Any]) -> str:
    return str(
        resolve_config_value(
            config,
            "base_url",
            cli_value=getattr(args, "base_url", None),
            default=DEFAULT_BASE_URL,
        )
    )


def resolve_login_settings(args: argparse.Namespace, config: dict[str, Any]) -> dict[str, Any]:
    password_env = resolve_config_value(
        config,
        "password_env",
        cli_value=getattr(args, "password_env", None),
    )
    encrypted_password = resolve_config_value(
        config,
        "encrypted_password",
        cli_value=getattr(args, "encrypted_password", None),
    )
    password = resolve_config_value(
        config,
        "password",
        cli_value=None,
    )
    return {
        "base_url": resolve_base_url(args, config),
        "user_id": resolve_config_value(
            config,
            "user_id",
            cli_value=getattr(args, "user_id", None),
            aliases=["username"],
            required=True,
        ),
        "org_id": resolve_config_value(
            config,
            "org_id",
            cli_value=getattr(args, "org_id", None),
            aliases=["org_code", "hospital_id"],
            required=True,
        ),
        "password": password,
        "password_env": password_env,
        "encrypted_password": encrypted_password,
        "tokey": resolve_config_value(
            config,
            "tokey",
            cli_value=getattr(args, "tokey", None),
            default="datafactory",
        ),
        "locale": normalize_locale(
            resolve_config_value(
                config,
                "locale",
                cli_value=getattr(args, "locale", None),
                default=DEFAULT_LOCALE,
            )
        ),
    }


def resolve_hospital_settings(args: argparse.Namespace, config: dict[str, Any]) -> dict[str, Any]:
    return {
        "base_url": resolve_base_url(args, config),
        "user_id": resolve_config_value(
            config,
            "user_id",
            cli_value=getattr(args, "user_id", None),
            aliases=["username"],
            required=True,
        ),
        "locale": normalize_locale(
            resolve_config_value(
                config,
                "locale",
                cli_value=getattr(args, "locale", None),
                default=DEFAULT_LOCALE,
            )
        ),
    }


def build_json_detail(
    *,
    steps: list[dict[str, Any]] | None = None,
    hops: list[dict[str, Any]] | None = None,
) -> str:
    return json.dumps(
        {"ver": "2.02", "steps": steps or [], "hops": hops or []},
        ensure_ascii=False,
        separators=(",", ":"),
    )


def build_job_payload(
    *,
    job_name: str,
    job_group_id: str | int,
    steps: list[dict[str, Any]] | None = None,
    hops: list[dict[str, Any]] | None = None,
    job_id: str | None = None,
    job_type: str = "job",
    parent_id: str | None = None,
    job_desc: str | None = None,
    job_class: str | None = None,
    json_detail: str | None = None,
    job_extra: dict[str, Any] | None = None,
) -> dict[str, Any]:
    return {
        "createBy": None,
        "createTime": None,
        "id": job_id,
        "isDel": 0,
        "isEnable": 0,
        "jobType": job_type,
        "parentId": parent_id,
        "jobClass": job_class,
        "jobDesc": job_desc,
        "jobGroupId": str(job_group_id),
        "jobName": job_name,
        "jsonDetail": json_detail
        if json_detail is not None
        else build_json_detail(steps=steps, hops=hops),
        "jobExtra": json.dumps(job_extra or {}, ensure_ascii=False, separators=(",", ":")),
        "remark": None,
        "updateBy": None,
        "updateTime": None,
    }


def build_flow_payload(
    *,
    flow_name: str,
    workflow_group_id: str | int,
    steps: list[dict[str, Any]] | None = None,
    hops: list[dict[str, Any]] | None = None,
    flow_id: str | None = None,
    flow_desc: str | None = None,
    flow_content: str | None = None,
) -> dict[str, Any]:
    return {
        "flowDesc": flow_desc,
        "flowName": flow_name,
        "id": flow_id,
        "isDel": 0,
        "isEnable": 0,
        "workflowGroup": {"id": str(workflow_group_id)},
        "flowContent": flow_content
        if flow_content is not None
        else build_json_detail(steps=steps, hops=hops),
    }


def endpoint_for(kind: str) -> str:
    if kind in {"job", "transform", "subjob", "subtransform"}:
        return "/dataIntegration/api/v1/dfDiJob/save"
    if kind == "flow":
        return "/dispatchCenterService/api/v1/dfScWorkflow/save"
    raise ValueError(f"unsupported save kind: {kind}")


def auth_headers_from_env() -> dict[str, str]:
    token = os.environ.get("DF_TOKEN") or os.environ.get("DF_BEARER")
    if not token:
        raise SystemExit("set DF_TOKEN or DF_BEARER before making authenticated requests")
    return build_headers(
        token,
        tokey=os.environ.get("DF_TOKEY", "datafactory"),
        ticket=os.environ.get("DF_TICKET"),
        accept_system_org=os.environ.get("DF_ACCEPT_SYSTEM_ORG"),
        locale=os.environ.get("DF_LOCALE", DEFAULT_LOCALE),
    )


def request_json(
    method: str,
    url: str,
    *,
    headers: dict[str, str],
    data: dict[str, Any] | None = None,
    timeout: int = 30,
) -> Any:
    body = None
    if data is not None:
        body = json.dumps(data, ensure_ascii=False).encode("utf-8")
    request = urllib.request.Request(url, data=body, headers=headers, method=method)
    try:
        with urllib.request.urlopen(request, timeout=timeout) as response:
            raw = response.read().decode("utf-8")
    except urllib.error.HTTPError as exc:
        raw = exc.read().decode("utf-8", errors="replace")
        raise SystemExit(f"HTTP {exc.code}: {raw}") from exc
    try:
        return json.loads(raw)
    except json.JSONDecodeError:
        return raw


def print_json(value: Any) -> None:
    print(json.dumps(value, ensure_ascii=False, indent=2))


def load_json_file(path: str) -> Any:
    with open(path, "r", encoding="utf-8") as handle:
        return json.load(handle)


def cmd_payload(args: argparse.Namespace) -> None:
    steps = load_json_file(args.steps) if args.steps else []
    hops = load_json_file(args.hops) if args.hops else []
    if args.kind == "flow":
        payload = build_flow_payload(
            flow_name=args.name,
            workflow_group_id=args.group_id,
            steps=steps,
            hops=hops,
            flow_id=args.id,
            flow_desc=args.desc,
        )
    else:
        payload = build_job_payload(
            job_name=args.name,
            job_group_id=args.group_id,
            steps=steps,
            hops=hops,
            job_id=args.id,
            job_type=args.kind,
            parent_id=args.parent_id,
            job_desc=args.desc,
        )
    print_json(payload)


def cmd_save(args: argparse.Namespace) -> None:
    config = load_login_config(args.config)
    payload = load_json_file(args.payload)
    endpoint = endpoint_for(args.kind)
    url = resolve_base_url(args, config).rstrip("/") + endpoint
    request_preview = {
        "method": "POST",
        "url": url,
        "headers": {
            "Content-Type": "application/json",
            "X-LOCALE": normalize_locale(os.environ.get("DF_LOCALE", DEFAULT_LOCALE)),
            "Authorization": f"{os.environ.get('DF_TOKEY', 'datafactory')}@<DF_TOKEN>",
            "ticket": "<DF_TICKET optional>",
            "Accept-system-org": "<DF_ACCEPT_SYSTEM_ORG optional>",
        },
        "payload": payload,
    }
    if not args.execute:
        print_json({"dryRun": True, "request": request_preview})
        return
    result = request_json("POST", url, headers=auth_headers_from_env(), data=payload)
    print_json(result)


def cmd_login(args: argparse.Namespace) -> None:
    config = load_login_config(args.config)
    settings = resolve_login_settings(args, config)
    if settings["encrypted_password"]:
        password = settings["encrypted_password"]
        password_is_encrypted = True
    elif settings["password_env"]:
        password = os.environ.get(settings["password_env"])
        if password is None:
            raise SystemExit(f"environment variable {settings['password_env']} is not set")
        password_is_encrypted = False
    elif settings["password"]:
        password = settings["password"]
        password_is_encrypted = False
    else:
        password = getpass.getpass("DataFactory password: ")
        password_is_encrypted = False

    payload = build_login_payload(
        user_id=settings["user_id"],
        password=password,
        org_id=settings["org_id"],
        password_is_encrypted=password_is_encrypted,
    )
    headers = {"Content-Type": "application/json", "X-LOCALE": settings["locale"]}
    result = request_json(
        "POST",
        settings["base_url"].rstrip("/") + LOGIN_ENDPOINT,
        headers=headers,
        data=payload,
    )
    env = extract_login_auth_env(
        result,
        org_id=settings["org_id"],
        tokey=settings["tokey"],
        locale=settings["locale"],
    )
    if args.format == "json":
        print_json(env)
    else:
        print(format_shell_exports(env))


def cmd_hospitals(args: argparse.Namespace) -> None:
    config = load_login_config(args.config)
    settings = resolve_hospital_settings(args, config)
    headers = {"Content-Type": "application/json", "X-LOCALE": settings["locale"]}
    result = request_json(
        "POST",
        settings["base_url"].rstrip("/") + HOSPITAL_INFO_ENDPOINT,
        headers=headers,
        data=build_hospital_info_payload(settings["user_id"]),
    )
    print_json(result)


def cmd_list_jobs(args: argparse.Namespace) -> None:
    config = load_login_config(args.config)
    url = resolve_base_url(args, config).rstrip("/") + "/dataIntegration/api/v1/dfDiJob/list"
    payload = build_job_list_payload(
        page_num=args.page_num,
        page_size=args.page_size,
        name_like=args.name_like,
    )
    result = request_json("POST", url, headers=auth_headers_from_env(), data=payload)
    print_json(result)


def cmd_get_job(args: argparse.Namespace) -> None:
    config = load_login_config(args.config)
    url = resolve_base_url(args, config).rstrip("/") + f"/dataIntegration/api/v1/dfDiJob/get/{args.job_id}"
    result = request_json("GET", url, headers=auth_headers_from_env())
    print_json(result)


def cmd_list_datasources(args: argparse.Namespace) -> None:
    """List all datasources or search by name."""
    config = load_login_config(args.config)
    url = resolve_base_url(args, config).rstrip("/") + DATASOURCE_LIST_ENDPOINT
    payload = build_datasource_list_payload()
    result = request_json("POST", url, headers=auth_headers_from_env(), data=payload)
    if not result.get("success"):
        print_json(result)
        return
    datasources = result.get("data", [])
    if args.name:
        # Search by name
        ds = find_datasource_by_name(datasources, args.name)
        if ds:
            print_json(ds)
        else:
            names = [ds.get("name") for ds in datasources]
            raise SystemExit(f"datasource not found: {args.name}. Available names: {names[:20]}...")
    else:
        # List all
        summary = [{"name": ds.get("name"), "type": ds.get("type"), "dbName": ds.get("dbName"), "datasourceId": ds.get("datasourceId")} for ds in datasources]
        print_json({"total": len(datasources), "datasources": summary})


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description="DataFactory job-design API helper")
    parser.add_argument("--base-url")
    parser.add_argument("--config", default=str(DEFAULT_CONFIG_PATH))
    subparsers = parser.add_subparsers(dest="command", required=True)

    payload = subparsers.add_parser("payload", help="build a save payload locally")
    payload.add_argument("--kind", choices=["job", "transform", "flow"], default="job")
    payload.add_argument("--name", required=True)
    payload.add_argument("--group-id", required=True)
    payload.add_argument("--id")
    payload.add_argument("--parent-id")
    payload.add_argument("--desc")
    payload.add_argument("--steps", help="JSON file containing steps array")
    payload.add_argument("--hops", help="JSON file containing hops array")
    payload.set_defaults(func=cmd_payload)

    save = subparsers.add_parser("save", help="POST a payload, dry-run by default")
    save.add_argument("--kind", choices=["job", "transform", "flow"], default="job")
    save.add_argument("--payload", required=True)
    save.add_argument("--execute", action="store_true")
    save.set_defaults(func=cmd_save)

    login = subparsers.add_parser("login", help="login and print DF_* exports")
    login.add_argument("--user-id", "--username", dest="user_id")
    login.add_argument("--org-id")
    login.add_argument(
        "--password-env",
        help="read the plaintext password from this environment variable instead of prompting",
    )
    login.add_argument(
        "--encrypted-password",
        help="use an already frontend-encrypted password value",
    )
    login.add_argument("--tokey")
    login.add_argument("--locale")
    login.add_argument("--format", choices=["shell", "json"], default="shell")
    login.set_defaults(func=cmd_login)

    hospitals = subparsers.add_parser("hospitals", help="read login hospital/org options")
    hospitals.add_argument("--user-id", "--username", dest="user_id")
    hospitals.add_argument("--locale")
    hospitals.set_defaults(func=cmd_hospitals)

    list_jobs = subparsers.add_parser("list-jobs", help="read-only job search")
    list_jobs.add_argument("--name-like")
    list_jobs.add_argument("--page-num", type=int, default=1)
    list_jobs.add_argument("--page-size", type=int, default=15)
    list_jobs.set_defaults(func=cmd_list_jobs)

    get_job = subparsers.add_parser("get-job", help="read-only job detail")
    get_job.add_argument("job_id")
    get_job.set_defaults(func=cmd_get_job)

    list_datasources = subparsers.add_parser("list-datasources", help="list datasources or get by name")
    list_datasources.add_argument("--name", help="exact datasource name to find")
    list_datasources.set_defaults(func=cmd_list_datasources)

    return parser


def main(argv: list[str] | None = None) -> int:
    parser = build_parser()
    args = parser.parse_args(argv)
    args.func(args)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
