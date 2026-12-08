import base64
import requests
import json
import sys
import re
import os
import subprocess
import time
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime
from pathlib import Path
from urllib.parse import urlsplit, urlunsplit

RUNTIME_ROOT = Path(__file__).resolve().parents[2]
DEFAULT_LOGIN_PATH = "/portalService/portal/login/userLogin"
DEFAULT_LOGIN_PAGE_PATH = "/webui-datafactory/login/"
DEFAULT_TOKEY = "datafactory"
DEFAULT_LOGIN_TIMEOUT = 30
DEFAULT_API_REQUEST_TIMEOUT = 30
FRONTEND_AES_KEY = "Yv+A7casjhgCl9wzpb9AHzH/N1s7faCb"
FRONTEND_AES_IV = "5e8y6w45ju8w9jq8"
DATAFACTORY_SYNC_JOB_SUFFIXES = ("定时同步", "同步")
DATAFACTORY_CHILD_JOB_VERSION_SUFFIX_PATTERN = re.compile(r"_(?:5[0-9X]|60)$", re.IGNORECASE)
DATAFACTORY_NEW_LOGIC_MIN_VERSION = 2604


def resolve_df_version(config):
    """读取脚本来源中配置的 DF 版本号（V2612 / V2604 / V2505 ...）。"""
    job_config = config.get("job") or {}
    api_config = config.get("api") or {}
    return str(
        config.get("df_version")
        or config.get("version")
        or job_config.get("version")
        or api_config.get("version")
        or ""
    ).strip()


def uses_new_datafactory_logic(version):
    """DF 版本 >= V2604 使用新作业模型和新 /dataintegration 接口。"""
    text = str(version or "").strip().upper()
    match = re.match(r"^V?(\d+)", text)
    return bool(match and int(match.group(1)) >= DATAFACTORY_NEW_LOGIC_MIN_VERSION)


def load_config(config_path):
    with open(config_path, "r", encoding="utf-8") as f:
        return json.load(f)


def postgres_connect_kwargs(db_config):
    db_config = dict(db_config or {})
    host = str(db_config.get("host") or "").strip()
    database = str(db_config.get("database") or db_config.get("dbname") or "").strip()
    username = str(db_config.get("username") or db_config.get("user") or "").strip()
    if not host or not database or not username:
        raise ValueError("缺少 DataFactory 数据库连接配置，请在工具数据源维护中填写 DF 数据库的 host/database/username")
    kwargs = {
        "host": host,
        "port": int(db_config.get("port") or 5432),
        "dbname": database,
        "user": username,
        "password": str(db_config.get("password") or ""),
        "connect_timeout": int(db_config.get("connect_timeout") or db_config.get("connectTimeout") or 10),
    }
    sslmode = str(db_config.get("sslmode") or "").strip()
    schema = str(db_config.get("schema") or "").strip()
    if sslmode:
        kwargs["sslmode"] = sslmode
    if schema:
        kwargs["options"] = f"-c search_path={schema}"
    return kwargs


def default_postgres_connector(**kwargs):
    try:
        import psycopg

        return psycopg.connect(**kwargs)
    except ImportError:
        try:
            import psycopg2

            return psycopg2.connect(**kwargs)
        except ImportError as exc:
            raise RuntimeError("缺少 PostgreSQL 驱动，无法连接 DataFactory 数据库；请安装 psycopg 或 psycopg2") from exc


def connect_database(db_config, connector=None):
    connect = connector or default_postgres_connector
    return connect(**postgres_connect_kwargs(db_config))


def first_present(*values):
    for value in values:
        if value is not None and value != "":
            return value
    return None


def bounded_legacy_timeout(value, default=DEFAULT_API_REQUEST_TIMEOUT):
    return max(1, min(int(first_present(value, default)), default))


def build_login_url(base_url, login_path=DEFAULT_LOGIN_PATH):
    parts = urlsplit(str(base_url or ""))
    if not parts.scheme or not parts.netloc:
        raise ValueError("api.base_url 必须包含协议、IP 和端口，才能推导登录地址")
    path = str(login_path or DEFAULT_LOGIN_PATH).strip() or DEFAULT_LOGIN_PATH
    if not path.startswith("/"):
        path = f"/{path}"
    return urlunsplit((parts.scheme, parts.netloc, path, "", ""))


def build_login_page_url(base_url, login_page_path=DEFAULT_LOGIN_PAGE_PATH):
    parts = urlsplit(str(base_url or ""))
    if not parts.scheme or not parts.netloc:
        raise ValueError("api.base_url 必须包含协议、IP 和端口，才能推导登录页面")
    path = str(login_page_path or DEFAULT_LOGIN_PAGE_PATH).strip() or DEFAULT_LOGIN_PAGE_PATH
    if not path.startswith("/"):
        path = f"/{path}"
    return urlunsplit((parts.scheme, parts.netloc, path, "", ""))


def frontend_encrypt_password(password):
    try:
        from cryptography.hazmat.primitives import padding
        from cryptography.hazmat.primitives.ciphers import Cipher, algorithms, modes

        key = FRONTEND_AES_KEY.encode("utf-8")
        iv = FRONTEND_AES_IV.encode("utf-8")
        padder = padding.PKCS7(128).padder()
        padded = padder.update(str(password).encode("utf-8")) + padder.finalize()
        encryptor = Cipher(algorithms.AES(key), modes.CBC(iv)).encryptor()
        encrypted = encryptor.update(padded) + encryptor.finalize()
        return base64.b64encode(encrypted).decode("ascii")
    except ImportError:
        pass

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
            input=str(password),
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            check=True,
        )
    except FileNotFoundError as exc:
        raise RuntimeError("缺少 cryptography 且 node 不可用，无法按 DataFactory 前端规则加密登录密码") from exc
    except subprocess.CalledProcessError as exc:
        raise RuntimeError(f"DataFactory 登录密码加密失败: {exc.stderr.strip()}") from exc
    return result.stdout.strip()


def resolve_login_config(api_config):
    raw_login = api_config.get("login") or api_config.get("auth") or {}
    if raw_login and not isinstance(raw_login, dict):
        raise ValueError("api.login 配置必须是 JSON 对象")

    password_env = first_present(raw_login.get("password_env"), api_config.get("password_env"))
    password = None
    if password_env:
        password = os.environ.get(str(password_env))
        if password is None:
            raise ValueError(f"环境变量 {password_env} 未设置，无法读取 DataFactory 登录密码")
    password = first_present(password, raw_login.get("password"), api_config.get("password"))

    login_config = {
        "username": str(
            first_present(
                raw_login.get("username"),
                raw_login.get("login_account"),
                raw_login.get("account"),
                raw_login.get("user_id"),
                api_config.get("username"),
                api_config.get("login_account"),
                api_config.get("account"),
            )
            or ""
        ),
        "password": str(password or ""),
        "org_id": first_present(
            raw_login.get("org_id"),
            raw_login.get("orgId"),
            api_config.get("org_id"),
            api_config.get("accept_system_org"),
            1,
        ),
        "tokey": str(first_present(raw_login.get("tokey"), api_config.get("tokey"), DEFAULT_TOKEY)),
    }
    login_path = first_present(raw_login.get("path"), raw_login.get("login_path"), api_config.get("login_path"))
    login_page = first_present(
        raw_login.get("login_page"),
        raw_login.get("loginPage"),
        api_config.get("login_page"),
        api_config.get("loginPage"),
    )
    encrypted_password = first_present(
        raw_login.get("encrypted_password"),
        raw_login.get("encryptedPassword"),
        api_config.get("encrypted_password"),
        api_config.get("encryptedPassword"),
    )
    if login_path:
        login_config["path"] = str(login_path)
    if login_page:
        login_config["login_page"] = str(login_page)
    if encrypted_password:
        login_config["encrypted_password"] = str(encrypted_password)
    if not login_config["username"] or (not login_config["password"] and not login_config.get("encrypted_password")):
        raise ValueError("缺少 DataFactory 登录账号或密码，请配置 api.login.username 和 api.login.password")
    return login_config


def build_login_payload(login_config, encrypt_password_func=None):
    password = login_config.get("encrypted_password")
    if not password:
        encrypt_func = encrypt_password_func or frontend_encrypt_password
        password = encrypt_func(login_config["password"])
    return {
        "orgId": str(login_config.get("org_id", 1)),
        "password": password,
        "userId": login_config["username"],
    }


def extract_login_token(payload):
    data = payload.get("data", payload) if isinstance(payload, dict) else {}
    if not isinstance(data, dict):
        return ""
    for key in ("portal_accessToken", "accessToken", "token"):
        value = data.get(key)
        if value:
            return str(value)
    return ""


def request_login_token(base_url, login_config, timeout=DEFAULT_LOGIN_TIMEOUT):
    login_url = build_login_url(base_url, login_config.get("path", DEFAULT_LOGIN_PATH))
    payload = build_login_payload(login_config)
    response = requests.post(
        login_url,
        headers={"Content-Type": "application/json", "Accept": "application/json"},
        json=payload,
        timeout=timeout,
    )
    response.raise_for_status()
    result = response.json()
    token = extract_login_token(result)
    if token:
        return token
    message = result.get("errorDetail") or result.get("msg") or result.get("message") or result
    raise RuntimeError(f"DataFactory 登录未返回 token: {message}")


def resolve_api_config(api_config, login_token_func=None):
    resolved = dict(api_config or {})
    if resolved.get("authorization"):
        return resolved

    base_url = resolved.get("base_url")
    if not base_url:
        raise ValueError("api.base_url 不能为空")
    explicit_timeout = first_present(
        resolved.get("login_timeout"),
        resolved.get("request_timeout"),
        resolved.get("api_timeout"),
    )
    timeout = int(explicit_timeout) if explicit_timeout is not None else bounded_legacy_timeout(
        resolved.get("timeout"),
        DEFAULT_LOGIN_TIMEOUT,
    )
    login_config = resolve_login_config(resolved)
    login_func = login_token_func or request_login_token
    token = login_func(base_url, login_config, timeout=timeout)
    tokey = login_config.get("tokey", DEFAULT_TOKEY)
    resolved["authorization"] = token if "@" in str(token) else f"{tokey}@{token}"
    return resolved


def resolve_job_name(config, cli_job_name=""):
    cli_job_name = str(cli_job_name or "").strip()
    if cli_job_name:
        return cli_job_name
    return str((config.get("job") or {}).get("job_name") or config.get("job_name") or "").strip()


def resolve_job_id(config, cli_job_id=""):
    cli_job_id = str(cli_job_id or "").strip()
    if cli_job_id:
        return cli_job_id
    job_config = config.get("job") or {}
    return str(
        job_config.get("job_id")
        or job_config.get("id")
        or config.get("job_id")
        or ""
    ).strip()


def parse_cli_args(argv):
    config_path = argv[1]
    job_name = ""
    job_id = ""
    target_tables = []
    index = 2
    while index < len(argv):
        arg = argv[index]
        if arg in ("--job-id", "--parent-job-id") and index + 1 < len(argv):
            job_id = argv[index + 1]
            index += 2
            continue
        if arg.startswith("--job-id=") or arg.startswith("--parent-job-id="):
            job_id = arg.split("=", 1)[1]
            index += 1
            continue
        if arg == "--target-table" and index + 1 < len(argv):
            target_tables.append(argv[index + 1])
            index += 2
            continue
        if arg == "--target-tables" and index + 1 < len(argv):
            target_tables.extend(part.strip() for part in argv[index + 1].split(",") if part.strip())
            index += 2
            continue
        if arg.startswith("--target-table="):
            target_tables.append(arg.split("=", 1)[1])
            index += 1
            continue
        if arg.startswith("--target-tables="):
            target_tables.extend(part.strip() for part in arg.split("=", 1)[1].split(",") if part.strip())
            index += 1
            continue
        if not job_name:
            job_name = arg
        else:
            target_tables.append(arg)
        index += 1
    return config_path, job_name, job_id, target_tables


def safe_output_filename_part(value):
    part = str(value or "").strip()
    part = re.sub(r'[\\/:*?"<>|\s]+', "_", part)
    part = re.sub(r"_+", "_", part).strip("._ ")
    return part or "target"


def build_output_filename(job_name, target_tables=None):
    base = safe_output_filename_part(job_name) or "datafactory_job"
    targets = [
        safe_output_filename_part(normalize_child_job_table_name(table))
        for table in target_tables or []
        if str(table or "").strip()
    ]
    if targets:
        return f"{base}__{'_'.join(targets)}_sql_scripts.md"
    return f"{base}_sql_scripts.md"


def resolve_hospital_name(config):
    job_config = config.get("job") or {}
    return str(
        job_config.get("hospital_name")
        or job_config.get("org_name")
        or config.get("hospital_name")
        or ""
    ).strip()


def resolve_hospital_org_id(config):
    job_config = config.get("job") or {}
    api_config = config.get("api") or {}
    login_config = api_config.get("login") or {}
    return str(
        job_config.get("org_id")
        or config.get("org_id")
        or login_config.get("org_id")
        or login_config.get("orgId")
        or api_config.get("org_id")
        or api_config.get("accept_system_org")
        or ""
    ).strip()


def query_subjobs_legacy(conn, job_name, hospital_name="", hospital_org_id="", job_id=""):
    job_id = str(job_id or "").strip()
    if job_id and hospital_org_id:
        query = """
        SELECT DISTINCT child.id AS jobid, child.job_name, child.org_id
        FROM datatransfer_job child
        JOIN datatransfer_job parent
          ON child.parent_id = parent.id
         AND child.org_id = parent.org_id
        WHERE parent.id = %s
          AND parent.org_id = %s
          AND parent.is_del = 0
          AND parent.is_enable = 0
          AND child.is_del = 0
          AND child.is_enable = 0
        ORDER BY child.job_name
        """
        params = (job_id, hospital_org_id)
    elif job_id and hospital_name:
        query = """
        SELECT DISTINCT child.id AS jobid, child.job_name, child.org_id
        FROM datatransfer_job child
        JOIN datatransfer_job parent
          ON child.parent_id = parent.id
         AND child.org_id = parent.org_id
        JOIN sys_org org ON parent.org_id = org.org_id
        WHERE parent.id = %s
          AND org.org_name = %s
          AND parent.is_del = 0
          AND parent.is_enable = 0
          AND child.is_del = 0
          AND child.is_enable = 0
        ORDER BY child.job_name
        """
        params = (job_id, hospital_name)
    elif job_id:
        query = """
        SELECT DISTINCT child.id AS jobid, child.job_name, child.org_id
        FROM datatransfer_job child
        JOIN datatransfer_job parent
          ON child.parent_id = parent.id
         AND child.org_id = parent.org_id
        WHERE parent.id = %s
          AND parent.is_del = 0
          AND parent.is_enable = 0
          AND child.is_del = 0
          AND child.is_enable = 0
        ORDER BY child.job_name
        """
        params = (job_id,)
    elif hospital_org_id:
        query = """
        SELECT DISTINCT child.id AS jobid, child.job_name, child.org_id
        FROM datatransfer_job child
        JOIN datatransfer_job parent ON child.parent_id = parent.id
        WHERE parent.job_name = %s
          AND parent.org_id = %s
          AND child.org_id = parent.org_id
          AND parent.is_del = 0
          AND parent.is_enable = 0
          AND child.is_del = 0
          AND child.is_enable = 0
        ORDER BY child.job_name
        """
        params = (job_name, hospital_org_id)
    elif hospital_name:
        query = """
        SELECT DISTINCT child.id AS jobid, child.job_name, child.org_id
        FROM datatransfer_job child
        JOIN datatransfer_job parent ON child.parent_id = parent.id
        JOIN sys_org org ON parent.org_id = org.org_id
        WHERE parent.job_name = %s
          AND org.org_name = %s
          AND child.org_id = parent.org_id
          AND parent.is_del = 0
          AND parent.is_enable = 0
          AND child.is_del = 0
          AND child.is_enable = 0
        ORDER BY child.job_name
        """
        params = (job_name, hospital_name)
    else:
        query = """
        SELECT id AS jobid, job_name FROM datatransfer_job
        WHERE parent_id IN (
            SELECT id FROM datatransfer_job
            WHERE job_name = %s
        )
        AND is_del = 0
        AND is_enable = 0
        """
        params = (job_name,)
    cursor = conn.cursor()
    cursor.execute(query, params)
    results = cursor.fetchall()
    cursor.close()

    subjobs = []
    for row in results:
        subjob = {"jobid": row[0], "job_name": row[1]}
        if len(row) > 2:
            subjob["org_id"] = row[2]
        subjobs.append(subjob)
    return subjobs


def query_subjobs_new_df(conn, job_name, hospital_name="", hospital_org_id="", job_id=""):
    """新版 DF（2612 数据集成）按 etl_job / etl_task 查子任务。

    新版库里 datatransfer_job 是空表，作业定义在 etl_job（父）与
    etl_task（子，id 即新版接口的 taskId）中。
    """
    job_id = str(job_id or "").strip()
    conditions = ["COALESCE(parent.is_del, 0) = 0", "COALESCE(child.is_del, 0) = 0"]
    params = []
    if job_id:
        conditions.append("parent.id = %s")
        params.append(job_id)
    elif job_name:
        conditions.append("parent.job_name = %s")
        params.append(job_name)
    else:
        return []
    hospital_org_id = str(hospital_org_id or "").strip()
    if hospital_org_id:
        conditions.append("child.org_id = %s")
        params.append(hospital_org_id)
    elif hospital_name:
        conditions.append("org.org_name = %s")
        params.append(hospital_name)
    query = f"""
    SELECT DISTINCT child.id AS jobid, child.task_name AS job_name, child.org_id
    FROM etl_task child
    JOIN etl_job parent ON child.job_id = parent.id
    LEFT JOIN sys_org org ON child.org_id = org.org_id
    WHERE {' AND '.join(conditions)}
    ORDER BY child.task_name
    """
    cursor = conn.cursor()
    try:
        cursor.execute(query, tuple(params))
        results = cursor.fetchall()
    finally:
        cursor.close()

    subjobs = []
    for row in results:
        subjob = {"jobid": row[0], "job_name": row[1]}
        if len(row) > 2:
            subjob["org_id"] = row[2]
        subjobs.append(subjob)
    return subjobs


def query_subjobs(conn, job_name, hospital_name="", hospital_org_id="", job_id="", version=""):
    """按 DF 版本选择作业模型；未传版本时保留旧的自动探测行为。"""
    version = str(version or "").strip()
    if version:
        if uses_new_datafactory_logic(version):
            return query_subjobs_new_df(conn, job_name, hospital_name, hospital_org_id, job_id)
        return query_subjobs_legacy(conn, job_name, hospital_name, hospital_org_id, job_id)
    try:
        subjobs = query_subjobs_legacy(conn, job_name, hospital_name, hospital_org_id, job_id)
    except Exception as exc:
        print(f"  旧版 DF 作业表查询失败（忽略）：{exc}")
        subjobs = []
    if subjobs:
        return subjobs
    try:
        new_subjobs = query_subjobs_new_df(conn, job_name, hospital_name, hospital_org_id, job_id)
    except Exception as exc:
        print(f"  新版 DF 作业表查询失败：{exc}")
        return []
    if new_subjobs:
        print(f"  旧版作业表未命中，已切换到新版 DF（etl_job / etl_task），共 {len(new_subjobs)} 个子任务")
    return new_subjobs


def normalize_child_job_table_name(job_name):
    name = clean_identifier(job_name)
    # 子作业名称可附带全角或半角括号的中文说明，例如
    # WN_FIN_QCTAG_COST_ACCT（成本核算事实表）。说明不属于目标表名。
    name = re.sub(r"[（(][^（）()]*[）)]\s*$", "", name).strip()
    for suffix in DATAFACTORY_SYNC_JOB_SUFFIXES:
        if name.endswith(suffix):
            name = name[: -len(suffix)].strip()
            break
    name = DATAFACTORY_CHILD_JOB_VERSION_SUFFIX_PATTERN.sub("", name)
    return clean_identifier(name)


def child_job_table_candidates(job_name):
    """返回子作业名可严格映射的目标表候选。"""
    table_name = normalize_child_job_table_name(job_name)
    if not table_name:
        return set()
    candidates = {table_name}
    # WN_ 是上传作业命名空间；保留原名，也允许同名 HDW 事实表匹配。
    if table_name.upper().startswith("WN_") and len(table_name) > 3:
        candidates.add(table_name[3:])
    return candidates


def filter_subjobs_by_targets(subjobs, target_tables):
    targets = {normalize_child_job_table_name(table) for table in target_tables or []}
    targets.discard("")
    if not targets:
        return list(subjobs or [])
    return [
        subjob
        for subjob in subjobs or []
        if child_job_table_candidates(subjob.get("job_name")).intersection(targets)
    ]


# DF 网页接口在批量拉取时偶发直接断开连接，按瞬时错误重试。
TRANSIENT_RETRY_ATTEMPTS = 3
TRANSIENT_RETRY_BACKOFF_SECONDS = 0.8
TRANSIENT_HTTP_STATUSES = frozenset({408, 425, 429, 500, 502, 503, 504})


def is_transient_request_error(exc):
    return isinstance(
        exc,
        (
            requests.exceptions.ConnectionError,
            requests.exceptions.Timeout,
            requests.exceptions.ChunkedEncodingError,
        ),
    )


def post_json_with_retry(url, *, headers, payload, timeout, attempts=TRANSIENT_RETRY_ATTEMPTS):
    """带重试的 POST：仅对瞬时连接错误和 5xx 重试。"""
    last_error = None
    for attempt in range(1, max(1, attempts) + 1):
        try:
            response = requests.post(url, headers=headers, json=payload, timeout=timeout)
        except Exception as exc:
            if not is_transient_request_error(exc) or attempt >= attempts:
                raise
            last_error = exc
        else:
            if response.status_code not in TRANSIENT_HTTP_STATUSES or attempt >= attempts:
                return response
            last_error = None
        time.sleep(TRANSIENT_RETRY_BACKOFF_SECONDS * attempt)
    if last_error is not None:
        raise last_error
    return response


def build_api_headers(api_config, accept_system_org=None, include_content_type=False):
    headers = {
        "Authorization": api_config["authorization"],
        "Accept-system-org": str(accept_system_org or api_config.get("accept_system_org", 1)),
    }
    if include_content_type:
        headers["Content-Type"] = "application/json"
    return headers


def api_request_timeout(api_config):
    explicit_timeout = first_present(api_config.get("request_timeout"), api_config.get("api_timeout"))
    if explicit_timeout is not None:
        return int(explicit_timeout)
    return bounded_legacy_timeout(api_config.get("timeout"), DEFAULT_API_REQUEST_TIMEOUT)


def get_flink_job_json(api_config, jobid, accept_system_org=None):
    url = f"{api_config['base_url']}/dataIntegration/api/v1/flinkJobJson/getFlinkJobJson/{jobid}"
    headers = build_api_headers(api_config, accept_system_org=accept_system_org)

    try:
        response = requests.get(url, headers=headers, timeout=api_request_timeout(api_config))
    except requests.RequestException as exc:
        print(f"  获取Flink JSON请求失败: {exc}")
        return None
    if response.status_code == 200:
        try:
            result = response.json()
            if result.get("success"):
                return result.get("data")
            else:
                print(f"  获取Flink JSON失败: {result.get('errorDetail')}")
        except Exception as e:
            print(f"  JSON解析失败: {e}")
    return None


def generate_sql(api_config, flink_json, accept_system_org=None):
    url = f"{api_config['base_url']}/dataIntegration/api/v1/SqlParser/generateSQL"
    headers = build_api_headers(api_config, accept_system_org=accept_system_org, include_content_type=True)
    data = {"jsonDetail": flink_json}

    response = requests.post(url, headers=headers, json=data, timeout=api_request_timeout(api_config))
    print(f"  API响应状态码: {response.status_code}")
    print(f"  API响应文本长度: {len(response.text)}")

    if response.status_code == 200:
        try:
            result = response.json()
            print(f"  API响应success: {result.get('success')}")
            if result.get("success"):
                return result.get("data")
            else:
                print(f"  API错误信息: {result.get('errorDetail')}")
        except Exception as e:
            print(f"  JSON解析失败: {e}")
            print(f"  响应前500字符: {response.text[:500]}")
    else:
        print(f"  HTTP错误: {response.text[:500]}")
    return None


NEW_DATAFACTORY_API_PREFIX = "/dataintegration"


def datafactory_api_root(base_url):
    parts = urlsplit(str(base_url or ""))
    if not parts.scheme or not parts.netloc:
        raise ValueError("api.base_url 必须包含协议、IP 和端口")
    return f"{parts.scheme}://{parts.netloc}"


def new_dataintegration_base_url(api_config):
    return f"{datafactory_api_root(api_config.get('base_url'))}{NEW_DATAFACTORY_API_PREFIX}"


def supports_new_dataintegration_api(api_config):
    """新版 DataFactory 暴露 /dataintegration 服务；旧版对应的是 /dataIntegration。

    通过公开的 OpenAPI 文档探测一次并缓存到 api_config，旧版部署继续走原有接口。
    """
    cached = api_config.get("_supports_new_dataintegration")
    if cached is not None:
        return bool(cached)
    url = f"{new_dataintegration_base_url(api_config)}/v3/api-docs"
    supported = False
    try:
        timeout = max(1, min(int(api_request_timeout(api_config)), 5))
        response = requests.get(url, timeout=timeout)
        if response.status_code == 200 and "openapi" in response.text[:2000].lower():
            supported = True
    except requests.RequestException:
        supported = False
    api_config["_supports_new_dataintegration"] = supported
    return supported


def post_dataintegration(api_config, path, payload, accept_system_org=None):
    url = f"{new_dataintegration_base_url(api_config)}{path}"
    headers = build_api_headers(api_config, accept_system_org=accept_system_org, include_content_type=True)
    response = post_json_with_retry(
        url,
        headers=headers,
        payload=payload,
        timeout=api_request_timeout(api_config),
    )
    if response.status_code != 200:
        return None, f"HTTP {response.status_code}"
    try:
        result = response.json()
    except ValueError:
        return None, "响应不是 JSON"
    if not result.get("success"):
        error = result.get("errorDetail")
        message = error.get("message") if isinstance(error, dict) else error
        return None, str(message or "接口返回失败")
    return result.get("data"), ""


def get_task_detail(api_config, task_id, org_id, task_type="DF"):
    payload = {
        "id": int(task_id),
        "orgId": int(org_id),
        "taskType": task_type or "DF",
    }
    data, error = post_dataintegration(
        api_config,
        "/api/v1/task/getTaskDetail",
        payload,
        accept_system_org=org_id,
    )
    if isinstance(data, dict) and data:
        return data, ""
    return None, error or "未返回任务详情"


def generate_sql_from_task_detail(api_config, task_detail, org_id):
    data, error = post_dataintegration(
        api_config,
        "/api/v1/task/generateSql",
        task_detail,
        accept_system_org=org_id,
    )
    if isinstance(data, str) and data.strip():
        return data, ""
    return None, error or "接口未返回 SQL"


def sql_from_task_steps(task_detail):
    candidates = []
    for step in task_detail.get("stepList") or []:
        if not isinstance(step, dict):
            continue
        for key in ("sqlScript", "nestedSql"):
            value = step.get(key)
            if isinstance(value, str) and value.strip():
                candidates.append(value)
    return max(candidates, key=len) if candidates else ""


def task_api_candidates(conn, task_id, preferred_org):
    """返回可尝试的 (org_id, task_type) 组合：先当前机构，再 1，最后查 etl_task。"""
    candidates = []

    def add(org_id, task_type="DF"):
        org_id = str(org_id or "").strip()
        if not org_id:
            return
        item = (org_id, str(task_type or "DF").strip() or "DF")
        if item not in candidates:
            candidates.append(item)

    add(preferred_org)
    add("1")
    try:
        cursor = conn.cursor()
        cursor.execute("SELECT DISTINCT org_id, task_type FROM etl_task WHERE id = %s", (int(task_id),))
        for org_id, task_type in cursor.fetchall():
            add(org_id, task_type)
        cursor.close()
    except Exception as exc:  # 旧库没有 etl_task 时忽略，继续按当前机构尝试
        print(f"  查询任务机构失败（忽略）: {exc}")
    return candidates


def extract_task_sql_for_candidates(api_config, task_id, candidates):
    errors = []
    for org_id, task_type in candidates or []:
        detail, error = get_task_detail(api_config, task_id, org_id, task_type)
        if not detail:
            errors.append(f"{org_id}: {error}")
            continue
        sql, gen_error = generate_sql_from_task_detail(api_config, detail, org_id)
        if sql:
            return sql, "新版接口"
        step_sql = sql_from_task_steps(detail)
        if step_sql:
            return step_sql, "新版接口(脚本节点)"
        errors.append(f"{org_id}: {gen_error}")
    return "", "；".join(errors)


def extract_task_sql_via_new_api(api_config, conn, task_id, preferred_org):
    candidates = task_api_candidates(conn, task_id, preferred_org)
    return extract_task_sql_for_candidates(api_config, task_id, candidates)


def extract_legacy_job_script(conn, task_id):
    """新版 DF 没有该任务时，从旧 datatransfer_job.json_detail 的执行脚本节点取 SQL。"""
    try:
        cursor = conn.cursor()
        cursor.execute("SELECT json_detail FROM datatransfer_job WHERE id = %s", (int(task_id),))
        row = cursor.fetchone()
        cursor.close()
    except Exception:
        return ""
    if not row or not row[0]:
        return ""
    try:
        detail = json.loads(row[0])
    except ValueError:
        return ""
    candidates = []
    for step in detail.get("steps") or []:
        data = step.get("data") if isinstance(step, dict) else None
        if not isinstance(data, dict):
            continue
        for key in ("script", "sql", "sqlScript", "content"):
            value = data.get(key)
            if isinstance(value, str) and value.strip():
                candidates.append(value)
    return max(candidates, key=len) if candidates else ""


def strip_sql_comments(sql):
    sql = re.sub(r"/\*.*?\*/", "", sql or "", flags=re.DOTALL)
    return re.sub(r"--.*?$", "", sql, flags=re.MULTILINE)


def clean_identifier(identifier):
    return str(identifier or "").strip().strip('"').strip("`").upper()


def normalize_target_table_ref(schema, table):
    schema = clean_identifier(schema)
    table = clean_identifier(table)
    if not table:
        return ""
    if schema in {"TMP", "TEMP"} or table.startswith(("TMP_", "TEMP_")):
        return ""
    return f"{schema}.{table}" if schema else table


def extract_target_tables_from_sql(sql):
    """从执行 SQL 中提取真实目标表，忽略 tmp/temp 临时表。"""
    cleaned = strip_sql_comments(sql)
    identifier = r'(?:"[^"]+"|`[^`]+`|[A-Za-z_][A-Za-z0-9_]*)'
    table_ref = rf'(?:({identifier})\.)?({identifier})'
    patterns = (
        rf'\bINSERT\s+INTO\s+{table_ref}',
        rf'\bTRUNCATE\s+(?:TABLE\s+)?(?:ONLY\s+)?{table_ref}',
        rf'\bCREATE\s+(?:UNLOGGED\s+)?TABLE\s+(?:IF\s+NOT\s+EXISTS\s+)?{table_ref}',
    )

    refs = []
    seen = set()
    for pattern in patterns:
        for schema, table in re.findall(pattern, cleaned, flags=re.IGNORECASE):
            ref = normalize_target_table_ref(schema, table)
            if ref and ref not in seen:
                seen.add(ref)
                refs.append(ref)
    return refs


def infer_target_tables_from_sync_job(job_name, sql):
    """同步作业的 SQL 可能只有 SELECT，目标表需要从作业名或 HDW_MID.WN_* 来源推断。"""
    refs = []
    seen = set()

    name = str(job_name or "").strip()
    for suffix in ("定时同步", "同步"):
        if name.endswith(suffix):
            ref = normalize_target_table_ref("", name[: -len(suffix)].strip())
            if ref and ref not in seen:
                seen.add(ref)
                refs.append(ref)
            break

    cleaned = strip_sql_comments(sql)
    identifier = r'(?:"[^"]+"|`[^`]+`|[A-Za-z_][A-Za-z0-9_]*)'
    table_ref = rf'[`"]?HDW_MID[`"]?\s*\.\s*({identifier})'
    for table in re.findall(table_ref, cleaned, flags=re.IGNORECASE):
        table_name = clean_identifier(table)
        if table_name.startswith("WN_"):
            table_name = table_name[3:]
        ref = normalize_target_table_ref("", table_name)
        if ref and ref not in seen:
            seen.add(ref)
            refs.append(ref)

    return refs


def format_sql(sql):
    if not sql:
        return ""

    # 移除多余的空白行
    lines = sql.strip().split("\n")
    lines = [line for line in lines if line.strip()]

    # 基本格式化
    formatted_lines = []
    for line in lines:
        line = line.strip()
        # 在关键字前换行
        line = re.sub(
            r"\b(SELECT|FROM|JOIN|LEFT JOIN|RIGHT JOIN|INNER JOIN|WHERE|AND|OR|GROUP BY|ORDER BY|HAVING|LIMIT|UNION|UNION ALL|CASE|WHEN|THEN|ELSE|END)\b",
            r"\n\1",
            line,
        )
        # 在逗号后换行
        line = re.sub(r",", ",\n    ", line)
        # 在括号后换行（如果是函数调用）
        line = re.sub(r"\)\s+(AS|as)", ") AS", line)
        formatted_lines.append(line)

    # 重新组合
    formatted = "\n".join(formatted_lines)

    # 再次清理多余空白行
    lines = formatted.split("\n")
    lines = [line for line in lines if line.strip()]

    return "\n".join(lines)


def generate_markdown(job_name, subjobs, sql_scripts):
    markdown = f"""# 作业: {job_name} - SQL脚本

共 {len(subjobs)} 个子作业

"""

    for idx, subjob in enumerate(subjobs, 1):
        jobid = subjob["jobid"]
        job_name_sub = subjob["job_name"]
        sql = sql_scripts.get(jobid, "")
        target_tables = extract_target_tables_from_sql(sql)
        if not target_tables:
            target_tables = infer_target_tables_from_sync_job(job_name_sub, sql)
        target_table_line = f"目标表：{', '.join(target_tables)}\n\n" if target_tables else ""

        markdown += f"""## 子作业 {idx} (job{jobid} - {job_name_sub})

{target_table_line}
```sql
{format_sql(sql)}
```

"""

    return markdown


def main():
    if len(sys.argv) < 2:
        print("使用方法: python get_job_sql.py <config.json> [作业名称] [--job-id 父作业ID] [--target-table 表名 ...]")
        sys.exit(1)

    config_path, cli_job_name, cli_job_id, target_tables = parse_cli_args(sys.argv)

    try:
        # 加载配置
        print("加载配置文件...")
        config = load_config(config_path)
        df_version = resolve_df_version(config)
        job_name = resolve_job_name(config, cli_job_name)
        job_id = resolve_job_id(config, cli_job_id)
        job_display_name = job_name or job_id
        hospital_name = resolve_hospital_name(config)
        if not job_display_name:
            print("错误: 缺少作业名称或父作业ID，请通过命令行参数、config.job.job_name 或 config.job.job_id 配置")
            sys.exit(1)
        output_file = build_output_filename(job_display_name, target_tables)
        api_config = resolve_api_config(config["api"])
        if df_version:
            print(
                f"DataFactory 版本: {df_version}，"
                f"使用{'新' if uses_new_datafactory_logic(df_version) else '旧'}版 DF 作业逻辑"
            )

        # 连接数据库
        print("连接数据库...")
        conn = connect_database(config["db"])

        # 查询子作业信息
        print("查询子作业信息...")
        if hospital_name:
            print(f"医院名称: {hospital_name}")
        hospital_org_id = resolve_hospital_org_id(config)
        if hospital_org_id:
            print(f"机构ID: {hospital_org_id}")
        if job_id:
            print(f"父作业ID: {job_id}")
        subjobs = query_subjobs(conn, job_name, hospital_name, hospital_org_id, job_id=job_id, version=df_version)

        if not subjobs:
            print(f"未未找到作业: {job_display_name}")
            conn.close()
            sys.exit(1)

        print(f"找到 {len(subjobs)} 个子作业")
        if target_tables:
            filtered_subjobs = filter_subjobs_by_targets(subjobs, target_tables)
            print(f"按目标表过滤子作业: {', '.join(target_tables)}，命中 {len(filtered_subjobs)} / {len(subjobs)} 个")
            subjobs = filtered_subjobs
            if not subjobs:
                print("未找到匹配目标表的子作业")
                conn.close()
                sys.exit(1)

        # 获取SQL脚本
        sql_scripts = {}
        # 配置了版本时严格按版本选择接口；未配置版本时保留旧的自动探测。
        use_new_api = (
            uses_new_datafactory_logic(df_version)
            if df_version
            else supports_new_dataintegration_api(api_config)
        )
        new_api_results = {}
        if use_new_api:
            print("使用新版 DataFactory 接口（dataintegration），按任务 ID 获取抽取脚本")
            candidates_by_id = {
                subjob["jobid"]: task_api_candidates(
                    conn,
                    subjob["jobid"],
                    subjob.get("org_id") or api_config.get("accept_system_org", 1),
                )
                for subjob in subjobs
            }

            def fetch_new_api(item):
                subjob = item
                try:
                    return extract_task_sql_for_candidates(
                        api_config,
                        subjob["jobid"],
                        candidates_by_id.get(subjob["jobid"]) or [],
                    )
                except Exception as exc:
                    # 单个子作业失败不能拖垮整个父作业。
                    return "", f"请求异常: {exc}"

            workers = max(1, min(4, len(subjobs)))
            with ThreadPoolExecutor(max_workers=workers) as executor:
                fetched = list(executor.map(fetch_new_api, subjobs))
            new_api_results = {subjob["jobid"]: result for subjob, result in zip(subjobs, fetched)}

        for idx, subjob in enumerate(subjobs, 1):
            print(f"处理子作业 {idx}/{len(subjobs)}: {subjob['job_name']}")
            accept_system_org = subjob.get("org_id") or api_config.get("accept_system_org", 1)
            print(f"  Accept-system-org: {accept_system_org}")

            if use_new_api:
                sql, detail = new_api_results.get(subjob["jobid"], ("", "未获取"))
                if sql:
                    sql_scripts[subjob["jobid"]] = sql
                    print(f"  ✅ 获取到抽取脚本（{detail}，{len(sql)} 字符）")
                    continue
                legacy_sql = extract_legacy_job_script(conn, subjob["jobid"])
                if legacy_sql:
                    sql_scripts[subjob["jobid"]] = legacy_sql
                    print(f"  ✅ 新版接口未命中，已从旧 DF 作业定义提取脚本（{len(legacy_sql)} 字符）")
                    continue
                print(f"  ⚠️ 未获取到抽取脚本: {detail}")
                continue

            # 获取Flink作业JSON
            flink_json = get_flink_job_json(api_config, subjob["jobid"], accept_system_org=accept_system_org)

            if not flink_json:
                print(f"  获取Flink作业JSON失败")
                continue

            # 生成SQL
            sql = generate_sql(api_config, flink_json, accept_system_org=accept_system_org)
            sql_scripts[subjob["jobid"]] = sql

        # 生成Markdown
        print("生成Markdown文件...")
        markdown = generate_markdown(job_display_name, subjobs, sql_scripts)

        # 输出文件
        with open(output_file, "w", encoding="utf-8") as f:
            f.write(markdown)

        print(f"成功输出文件: {output_file}")

        # 关闭数据库连接
        conn.close()

    except Exception as e:
        print(f"错误: {e}")
        sys.exit(1)


if __name__ == "__main__":
    main()
