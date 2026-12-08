#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Execute SQL through the DV datasource executeQuery API."""

import argparse
import base64
import csv
import json
import os
import ssl
import subprocess
import sys
import time
from decimal import Decimal
from pathlib import Path
from urllib.parse import urlsplit, urlunsplit
from urllib.error import HTTPError, URLError
from urllib.request import Request, urlopen


DEFAULT_ENDPOINT = "http://172.17.1.163:8090/prod-api/dvDataSource/executeQuery"
DEFAULT_LOGIN_PATH = "/prod-api/auth/loginUnencrypted"
DEFAULT_CAPTCHA_LOGIN_PATH = "/prod-api/auth/login"
DEFAULT_CAPTCHA_PATH = "/prod-api/captchaImage"
DEFAULT_LOGIN_TYPE = "3"
DEFAULT_CONFIG_PATH = Path(__file__).resolve().parents[1] / "config" / "bi_delivery.json"
LEGACY_CONFIG_PATH = Path(__file__).resolve().parents[1] / "config" / "dv_datasource.json"
SCRIPT_DIR = Path(__file__).resolve().parent
if str(SCRIPT_DIR) not in sys.path:
    sys.path.insert(0, str(SCRIPT_DIR))

import bi_delivery_config

DEFAULT_TIMEOUT = 60
DEFAULT_DATA_SOURCE_FIELD = "dsId"
DEFAULT_SQL_FIELD = "sql"
CAPTCHA_OCR_SIZE = (24, 32)
CAPTCHA_FONT_PATHS = (
    # Windows 便携包运行时使用系统字体；Windows 的字体目录不在包内，
    # 因此不能只保留 macOS/Linux 路径。
    str(Path(os.environ.get("WINDIR", r"C:\\Windows")) / "Fonts" / "arialbd.ttf"),
    str(Path(os.environ.get("WINDIR", r"C:\\Windows")) / "Fonts" / "ariblk.ttf"),
    str(Path(os.environ.get("WINDIR", r"C:\\Windows")) / "Fonts" / "verdanab.ttf"),
    str(Path(os.environ.get("WINDIR", r"C:\\Windows")) / "Fonts" / "tahomabd.ttf"),
    "/System/Library/Fonts/Supplemental/Arial Bold.ttf",
    "/System/Library/Fonts/Supplemental/Arial Black.ttf",
    "/System/Library/Fonts/Supplemental/Verdana Bold.ttf",
    "/System/Library/Fonts/Supplemental/Tahoma Bold.ttf",
    "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
    "/usr/share/fonts/truetype/liberation2/LiberationSans-Bold.ttf",
)
FRONTEND_AES_KEY = "Yv+A7casjhgCl9wzpb9AHzH/N1s7faCb"
FRONTEND_AES_IV = "5e8y6w45ju8w9jq8"
ROW_LIST_KEYS = ("records", "rows", "list", "dataList", "resultList", "items")
CONTAINER_KEYS = ("data", "result", "resultData", "payload")
ERROR_MESSAGE_KEYS = ("msg", "message", "error", "errorMessage", "warnMsg")
TOKEN_UPDATE_HINT = (
    "请检查 DV 登录账号/密码，或临时设置 DV_API_TOKEN 后重跑。"
)
TOKEN_EXPIRED_MARKERS = ("token已经过期", "token 已经过期", "token过期", "token expired")
LOGIN_TOKEN_KEYS = ("token", "accessToken", "access_token", "portal_accessToken")
_CAPTCHA_TEMPLATES = None
LOCAL_HTTPS_HOSTS = {"127.0.0.1", "localhost", "::1"}


def open_request(request, timeout=DEFAULT_TIMEOUT):
    """仅本机 HTTPS 转发允许忽略证书主机名不匹配，其他地址保持严格校验。"""
    target = getattr(request, "full_url", request)
    parts = urlsplit(str(target or ""))
    if parts.scheme.lower() == "https" and (parts.hostname or "").lower() in LOCAL_HTTPS_HOSTS:
        return urlopen(request, timeout=timeout, context=ssl._create_unverified_context())
    return urlopen(request, timeout=timeout)


class QueryExecutionError(RuntimeError):
    """Raised when the executeQuery API reports or returns an error."""


class DvProgrammingError(RuntimeError):
    """Raised for cursor-style misuse in the DV query adapter."""


def load_sql(sql=None, sql_file=None):
    if sql:
        return sql.strip()
    if sql_file:
        return Path(sql_file).read_text(encoding="utf-8").strip()
    raise ValueError("必须通过 --sql 或 --sql-file 提供 SQL")


def normalize_token(token):
    token = (token or "").strip()
    if not token:
        raise ValueError("缺少 API token，请配置登录账号密码，或设置 DV_API_TOKEN / --token")
    return token if token.lower().startswith("bearer ") else f"Bearer {token}"


def build_login_url(endpoint, login_path=DEFAULT_LOGIN_PATH):
    parts = urlsplit(str(endpoint or ""))
    if not parts.scheme or not parts.netloc:
        raise ValueError("endpoint 必须包含协议、IP 和端口，才能推导登录地址")
    path = str(login_path or DEFAULT_LOGIN_PATH).strip() or DEFAULT_LOGIN_PATH
    if not path.startswith("/"):
        path = f"/{path}"
    return urlunsplit((parts.scheme, parts.netloc, path, "", ""))


def parse_bool(value):
    if isinstance(value, bool):
        return value
    if isinstance(value, (int, float)):
        return value != 0
    text = str(value).strip().lower()
    if text in ("1", "true", "yes", "y", "on"):
        return True
    if text in ("0", "false", "no", "n", "off"):
        return False
    raise ValueError(f"无法解析布尔值: {value}")


def resolve_login_config(config, environ=None):
    environ = os.environ if environ is None else environ
    raw_login = config.get("login") or config.get("auth") or {}
    if raw_login and not isinstance(raw_login, dict):
        raise ValueError("login 配置必须是 JSON 对象")

    username = first_present(
        raw_login.get("username"),
        raw_login.get("login_account"),
        raw_login.get("account"),
        raw_login.get("user_id"),
        config.get("username"),
        config.get("login_account"),
        config.get("account"),
    )
    password = first_present(raw_login.get("password"), config.get("password"))
    password_env = first_present(raw_login.get("password_env"), config.get("password_env"))
    if not password and password_env:
        password = environ.get(str(password_env))
        if password is None:
            raise ValueError(f"环境变量 {password_env} 未设置，无法读取 DV 登录密码")
    login_path = first_present(raw_login.get("path"), raw_login.get("login_path"), config.get("login_path"))
    captcha_path = first_present(
        raw_login.get("captcha_path"),
        raw_login.get("captchaPath"),
        config.get("captcha_path"),
        config.get("captchaPath"),
    )
    encrypted_password = first_present(
        raw_login.get("encrypted_password"),
        raw_login.get("encryptedPassword"),
        config.get("encrypted_password"),
        config.get("encryptedPassword"),
    )
    password_encrypted = first_present(
        raw_login.get("password_encrypted"),
        raw_login.get("passwordEncrypted"),
        config.get("password_encrypted"),
        config.get("passwordEncrypted"),
    )
    login_type = first_present(
        raw_login.get("loginType"),
        raw_login.get("login_type"),
        config.get("loginType"),
        config.get("login_type"),
        DEFAULT_LOGIN_TYPE,
    )
    code = first_present(raw_login.get("code"), config.get("code"))
    uuid = first_present(raw_login.get("uuid"), config.get("uuid"))
    extra = raw_login.get("extra") or config.get("login_extra") or {}
    if extra and not isinstance(extra, dict):
        raise ValueError("login.extra 必须是 JSON 对象")

    login_config = {}
    if username:
        login_config["username"] = str(username)
    if password:
        login_config["password"] = str(password)
    login_config["path"] = str(login_path or DEFAULT_LOGIN_PATH)
    if captcha_path:
        login_config["captcha_path"] = str(captcha_path)
    if encrypted_password:
        login_config["encrypted_password"] = str(encrypted_password)
    if password_encrypted is not None:
        login_config["password_encrypted"] = parse_bool(password_encrypted)
    if code:
        login_config["code"] = str(code)
    if uuid:
        login_config["uuid"] = str(uuid)
    if login_type:
        login_config["loginType"] = str(login_type)
    if extra:
        login_config["extra"] = dict(extra)
    return login_config


def extract_login_token(payload):
    if not isinstance(payload, dict):
        return ""

    for key in LOGIN_TOKEN_KEYS:
        value = payload.get(key)
        if value:
            return str(value)

    for key in CONTAINER_KEYS:
        value = payload.get(key)
        if isinstance(value, dict):
            token = extract_login_token(value)
            if token:
                return token
    return ""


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
        raise QueryExecutionError("缺少 cryptography 且 node 不可用，无法按 DV 前端规则加密登录密码") from exc
    except subprocess.CalledProcessError as exc:
        raise QueryExecutionError(f"DV 登录密码加密失败: {exc.stderr.strip()}") from exc
    return result.stdout.strip()


def is_unencrypted_login(login_config):
    path = str((login_config or {}).get("path") or DEFAULT_LOGIN_PATH).strip().rstrip("/")
    return path.endswith("/loginUnencrypted")


def is_verification_code_error(payload):
    message = extract_error_message(payload).lower()
    return any(marker in message for marker in ("verification code", "captcha", "验证码"))


def is_unencrypted_login_forbidden_error(payload):
    message = extract_error_message(payload).lower()
    return any(marker in message for marker in ("接口未授权", "unauthorized", "forbidden"))


def build_login_payload(login_config, captcha=None, encrypt_password_func=None):
    username = (login_config or {}).get("username")
    password = (login_config or {}).get("password")
    encrypted_password = (login_config or {}).get("encrypted_password")
    if not username or (not password and not encrypted_password):
        raise ValueError("缺少 DV 登录账号或密码，请配置 login.username 和 login.password")

    if is_unencrypted_login(login_config):
        password_value = password or encrypted_password
    elif encrypted_password:
        password_value = encrypted_password
    elif (login_config or {}).get("password_encrypted"):
        password_value = password
    else:
        encrypt_func = encrypt_password_func or frontend_encrypt_password
        password_value = encrypt_func(password)

    payload = {
        "username": username,
        "password": password_value,
    }
    login_type = first_present(
        (login_config or {}).get("loginType"),
        (login_config or {}).get("login_type"),
    )
    if login_type:
        payload["loginType"] = str(login_type)
    if not is_unencrypted_login(login_config):
        captcha = captcha or {}
        code = first_present((login_config or {}).get("code"), captcha.get("code"))
        uuid = first_present((login_config or {}).get("uuid"), captcha.get("uuid"))
        if code:
            payload["code"] = str(code)
        if uuid:
            payload["uuid"] = str(uuid)
    payload.update((login_config or {}).get("extra") or {})
    return payload


def request_captcha(endpoint, login_config=None, timeout=DEFAULT_TIMEOUT):
    login_config = login_config or {}
    captcha_url = build_login_url(endpoint, login_config.get("captcha_path", DEFAULT_CAPTCHA_PATH))
    request = Request(
        captcha_url,
        data=b"{}",
        headers={
            "Content-Type": "application/json",
            "Accept": "application/json",
        },
        method="POST",
    )
    try:
        with open_request(request, timeout=timeout) as response:
            response_body = response.read().decode("utf-8")
    except HTTPError as exc:
        response_body = exc.read().decode("utf-8", errors="replace")
        raise QueryExecutionError(f"DV 验证码获取失败 HTTP {exc.code}: {response_body}") from exc
    except OSError as exc:
        # 远端网关偶发直接断开连接（RemoteDisconnected/超时），交给
        # resolve_captcha 的重试循环处理，不能直接中断登录。
        raise QueryExecutionError(f"请求 DV 验证码接口失败: {exc}") from exc

    try:
        response_payload = json.loads(response_body)
    except json.JSONDecodeError as exc:
        raise QueryExecutionError(f"DV 验证码接口返回的不是合法 JSON: {response_body[:500]}") from exc

    data = response_payload.get("data") if isinstance(response_payload, dict) else None
    if not isinstance(data, dict):
        raise QueryExecutionError(f"DV 验证码接口未返回 data 对象: {extract_error_message(response_payload)}")
    image = first_present(data.get("img"), data.get("image"), data.get("captcha"))
    uuid = data.get("uuid")
    if not image or not uuid:
        raise QueryExecutionError("DV 验证码接口缺少 img 或 uuid")
    return {
        "uuid": str(uuid),
        "image": str(image),
    }


def solve_digit_captcha(image_base64):
    try:
        from PIL import Image, ImageDraw, ImageFont
        import io
    except Exception as exc:
        raise QueryExecutionError("未安装 PIL，无法自动识别 DV 验证码；请配置 login.code 和 login.uuid") from exc

    try:
        image = Image.open(io.BytesIO(base64.b64decode(image_base64))).convert("L")
    except Exception as exc:
        raise QueryExecutionError("DV 验证码图片无法解码") from exc

    digits = []
    for crop in split_captcha_digits(image):
        digit, _score = match_digit(crop, Image, ImageDraw, ImageFont)
        digit = correct_digit_by_shape(digit, crop)
        digits.append(digit)
    code = "".join(digits)
    if len(code) != 4 or not code.isdigit():
        raise QueryExecutionError("DV 验证码自动识别失败；请配置 login.code 和 login.uuid")
    return code


def split_captcha_digits(image):
    width, height = image.size
    columns = []
    for x in range(width):
        count = sum(1 for y in range(height) if image.getpixel((x, y)) < 140)
        if count:
            columns.append(x)

    runs = []
    start = None
    previous = None
    for x in columns:
        if start is None:
            start = x
        elif x > previous + 2:
            if previous - start > 3:
                runs.append((start, previous))
            start = x
        previous = x
    if start is not None and previous - start > 3:
        runs.append((start, previous))

    if len(runs) != 4:
        raise QueryExecutionError("DV 验证码无法稳定分割为 4 位数字；请配置 login.code 和 login.uuid")
    return [
        normalize_digit_image(image.crop((max(0, left - 2), 0, min(width, right + 3), height)))
        for left, right in runs
    ]


def normalize_digit_image(image):
    from PIL import Image

    image = image.convert("L").point(lambda pixel: 255 if pixel > 160 else 0)
    bbox = image.point(lambda pixel: 255 - pixel).getbbox()
    if bbox:
        image = image.crop(bbox)
    image.thumbnail((CAPTCHA_OCR_SIZE[0] - 4, CAPTCHA_OCR_SIZE[1] - 4), Image.Resampling.LANCZOS)
    normalized = Image.new("L", CAPTCHA_OCR_SIZE, 255)
    normalized.paste(
        image,
        ((CAPTCHA_OCR_SIZE[0] - image.width) // 2, (CAPTCHA_OCR_SIZE[1] - image.height) // 2),
    )
    return normalized.point(lambda pixel: 255 if pixel > 160 else 0)


def get_captcha_templates(Image, ImageDraw, ImageFont):
    global _CAPTCHA_TEMPLATES
    if _CAPTCHA_TEMPLATES is not None:
        return _CAPTCHA_TEMPLATES

    templates = []
    font_paths = [path for path in CAPTCHA_FONT_PATHS if Path(path).exists()]
    if not font_paths:
        raise QueryExecutionError("未找到验证码 OCR 字体；请配置 login.code 和 login.uuid")

    for font_path in font_paths:
        for size in range(28, 40, 2):
            font = ImageFont.truetype(font_path, size)
            for digit in "0123456789":
                for angle in range(-18, 19, 6):
                    canvas = Image.new("L", (50, 50), 255)
                    draw = ImageDraw.Draw(canvas)
                    bbox = draw.textbbox((0, 0), digit, font=font)
                    draw.text(
                        ((50 - (bbox[2] - bbox[0])) // 2, (50 - (bbox[3] - bbox[1])) // 2 - 4),
                        digit,
                        font=font,
                        fill=0,
                    )
                    rotated = canvas.rotate(angle, resample=Image.Resampling.BICUBIC, fillcolor=255)
                    templates.append((digit, normalize_digit_image(rotated)))

    _CAPTCHA_TEMPLATES = templates
    return templates


def match_digit(image, Image, ImageDraw, ImageFont):
    best_digit = None
    best_score = None
    image_pixels = image.load()
    for digit, template in get_captcha_templates(Image, ImageDraw, ImageFont):
        template_pixels = template.load()
        score = 0
        for y in range(CAPTCHA_OCR_SIZE[1]):
            for x in range(CAPTCHA_OCR_SIZE[0]):
                if (image_pixels[x, y] < 128) != (template_pixels[x, y] < 128):
                    score += 1
        if best_score is None or score < best_score:
            best_digit = digit
            best_score = score
    return best_digit, best_score


def correct_digit_by_shape(digit, image):
    if digit != "1":
        return digit

    bbox = image.point(lambda pixel: 255 - pixel).getbbox()
    if not bbox:
        return digit

    left, _top, right, _bottom = bbox
    black_left_half = 0
    for y in range(CAPTCHA_OCR_SIZE[1]):
        for x in range(0, CAPTCHA_OCR_SIZE[0] // 2):
            if image.getpixel((x, y)) < 128:
                black_left_half += 1

    if right - left >= 15 and black_left_half >= 30:
        return "4"
    return digit


def resolve_captcha(endpoint, login_config, timeout=DEFAULT_TIMEOUT):
    if (login_config or {}).get("code") and (login_config or {}).get("uuid"):
        return {
            "code": str(login_config["code"]),
            "uuid": str(login_config["uuid"]),
        }
    last_error = None
    for _attempt in range(5):
        try:
            captcha = request_captcha(endpoint, login_config, timeout=timeout)
            captcha["code"] = solve_digit_captcha(captcha["image"])
            return captcha
        except QueryExecutionError as exc:
            last_error = exc
    raise QueryExecutionError(f"DV 验证码连续 5 次获取或识别失败：{last_error}") from last_error


def request_login_token(endpoint, login_config, timeout=DEFAULT_TIMEOUT):
    login_url = build_login_url(endpoint, (login_config or {}).get("path", DEFAULT_LOGIN_PATH))
    last_error = None
    for attempt in range(1, 4):
        captcha = None if is_unencrypted_login(login_config) else resolve_captcha(endpoint, login_config, timeout=timeout)
        payload = build_login_payload(login_config, captcha=captcha)
        body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        request = Request(
            login_url,
            data=body,
            headers={
                "Content-Type": "application/json",
                "Accept": "application/json",
            },
            method="POST",
        )
        try:
            with open_request(request, timeout=timeout) as response:
                response_body = response.read().decode("utf-8")
            break
        except HTTPError as exc:
            response_body = exc.read().decode("utf-8", errors="replace")
            last_error = QueryExecutionError(f"DV 登录失败 HTTP {exc.code}: {response_body}")
        except OSError as exc:
            # RemoteDisconnected / ConnectionReset / 超时都按一次失败重试。
            last_error = QueryExecutionError(f"请求 DV 登录接口失败: {exc}")
        if attempt >= 3:
            raise last_error
        time.sleep(attempt)

    try:
        response_payload = json.loads(response_body)
    except json.JSONDecodeError as exc:
        raise QueryExecutionError(f"DV 登录接口返回的不是合法 JSON: {response_body[:500]}") from exc

    token = extract_login_token(response_payload)
    if token:
        return token
    if is_unencrypted_login(login_config) and (
        is_verification_code_error(response_payload) or is_unencrypted_login_forbidden_error(response_payload)
    ):
        fallback_config = dict(login_config or {})
        fallback_config["path"] = fallback_config.get("captcha_login_path") or DEFAULT_CAPTCHA_LOGIN_PATH
        return request_login_token(endpoint, fallback_config, timeout=timeout)
    raise QueryExecutionError(f"DV 登录未返回 token: {extract_error_message(response_payload)}")


def resolve_auth_token(
    config,
    endpoint,
    timeout,
    explicit_token=None,
    environ=None,
    login_token_func=None,
    force_refresh=False,
    config_path=None,
):
    environ = os.environ if environ is None else environ
    token = first_present(explicit_token, environ.get("DV_API_TOKEN"))
    if token:
        return token

    login_config = resolve_login_config(config, environ=environ)
    if login_config.get("username") or login_config.get("password"):
        login_func = login_token_func or request_login_token
        return login_func(endpoint, login_config, timeout=timeout)

    if not force_refresh:
        config_token = config.get("token")
        if config_token:
            return config_token

    return ""


def parse_extra_fields(values):
    extra = {}
    for value in values or []:
        if "=" not in value:
            raise ValueError(f"--extra 必须使用 key=value 格式: {value}")
        key, raw = value.split("=", 1)
        key = key.strip()
        if not key:
            raise ValueError(f"--extra 的 key 不能为空: {value}")
        extra[key] = parse_json_value(raw)
    return extra


def parse_json_value(value):
    value = value.strip()
    try:
        return json.loads(value)
    except json.JSONDecodeError:
        return value


def load_extra_json(extra_json=None, extra_json_file=None):
    if extra_json and extra_json_file:
        raise ValueError("--extra-json 和 --extra-json-file 只能使用一个")
    if extra_json_file:
        text = Path(extra_json_file).read_text(encoding="utf-8")
    elif extra_json:
        text = extra_json
    else:
        return {}
    data = json.loads(text)
    if not isinstance(data, dict):
        raise ValueError("extra JSON 必须是对象")
    return data


def load_config(config_path=None):
    path = Path(config_path) if config_path else DEFAULT_CONFIG_PATH
    legacy_path = path.with_name(LEGACY_CONFIG_PATH.name) if path.name == DEFAULT_CONFIG_PATH.name else LEGACY_CONFIG_PATH
    return bi_delivery_config.load_legacy_or_section(
        path,
        default_legacy_path=legacy_path,
        section="dv",
    )


def config_candidate_paths(path):
    path = Path(path)
    if path.name != DEFAULT_CONFIG_PATH.name:
        return [path]
    return [
        path.with_name(f"{path.stem}.example{path.suffix}"),
        path,
        path.with_name(f"{path.stem}.local{path.suffix}"),
    ]


def deep_merge_dicts(base, override):
    merged = dict(base or {})
    for key, value in (override or {}).items():
        if isinstance(value, dict) and isinstance(merged.get(key), dict):
            merged[key] = deep_merge_dicts(merged[key], value)
        else:
            merged[key] = value
    return merged


def build_payload(
    data_source_id,
    sql,
    data_source_field="dataSourceId",
    sql_field="sql",
    extra_fields=None,
):
    payload = dict(extra_fields or {})
    payload[data_source_field] = data_source_id
    payload[sql_field] = sql
    return payload


def data_source_id_from_entry(entry):
    if isinstance(entry, str):
        return entry
    if isinstance(entry, dict):
        for key in ("dsId", "ds_id", "dataSourceId", "data_source_id", "id", "code"):
            value = entry.get(key)
            if value:
                return str(value)
    return None


def resolve_data_source_id(config, requested):
    requested = str(requested or "").strip()
    if not requested:
        raise ValueError("缺少数据源 ID 或别名")

    data_sources = config.get("data_sources") or config.get("datasources") or {}
    database_dsids = config.get("database_dsids") or config.get("databaseDsids") or {}
    if requested in data_sources:
        ds_id = data_source_id_from_entry(data_sources[requested])
        if ds_id:
            chained_ds_id = data_source_id_from_entry(database_dsids.get(ds_id))
            if chained_ds_id:
                return chained_ds_id
            return ds_id

    if requested in database_dsids:
        ds_id = data_source_id_from_entry(database_dsids[requested])
        if ds_id:
            return ds_id

    return requested


def is_numeric_data_source_id(value):
    return str(value or "").strip().isdigit()


def normalize_data_source_match_key(value):
    text = str(value or "").strip().lower()
    if "?" in text:
        text = text.split("?", 1)[0]
    return text


def build_data_source_list_url(endpoint):
    parts = urlsplit(str(endpoint or ""))
    path = parts.path or ""
    if path.endswith("/executeQuery"):
        path = path.rsplit("/", 1)[0] + "/listAll"
    elif "/dvDataSource/" in path:
        path = path.split("/dvDataSource/", 1)[0] + "/dvDataSource/listAll"
    else:
        path = "/prod-api/dvDataSource/listAll"
    return urlunsplit((parts.scheme, parts.netloc, path, "", ""))


def extract_data_source_rows(payload):
    if not isinstance(payload, dict):
        return payload if isinstance(payload, list) else []
    data = payload.get("data")
    if isinstance(data, list):
        return data
    if isinstance(data, dict):
        for key in ROW_LIST_KEYS:
            rows = data.get(key)
            if isinstance(rows, list):
                return rows
    rows = payload.get("rows")
    return rows if isinstance(rows, list) else []


def discover_data_source_id(endpoint, token, identifier, timeout=DEFAULT_TIMEOUT):
    identifier = str(identifier or "").strip()
    if not identifier or is_numeric_data_source_id(identifier):
        return None
    target = normalize_data_source_match_key(identifier)
    if not target:
        return None
    request = Request(
        build_data_source_list_url(endpoint),
        data=b"{}",
        headers={
            "Authorization": normalize_token(token),
            "Content-Type": "application/json",
            "Accept": "application/json",
        },
        method="POST",
    )
    try:
        with open_request(request, timeout=int(timeout)) as response:
            payload = json.loads(response.read().decode("utf-8"))
    except (HTTPError, URLError, OSError, TimeoutError, json.JSONDecodeError, ValueError):
        return None
    rows = extract_data_source_rows(payload)
    for row in rows:
        if not isinstance(row, dict):
            continue
        candidates = (
            row.get("dbName"),
            row.get("databaseName"),
            row.get("database"),
            row.get("name"),
            row.get("dsName"),
            row.get("code"),
        )
        if any(normalize_data_source_match_key(candidate) == target for candidate in candidates):
            return data_source_id_from_entry(row)
    return None


def resolve_data_source_id_with_discovery(config, requested, endpoint, token, timeout=DEFAULT_TIMEOUT):
    resolved = resolve_data_source_id(config, requested)
    if is_numeric_data_source_id(resolved):
        return resolved
    discovered = discover_data_source_id(endpoint, token, resolved, timeout=timeout)
    if discovered:
        return discovered
    requested_text = str(requested or "").strip()
    if requested_text and requested_text != resolved:
        discovered = discover_data_source_id(endpoint, token, requested_text, timeout=timeout)
        if discovered:
            return discovered
    return resolved


def sql_literal(value):
    if value is None:
        return "NULL"
    if isinstance(value, bool):
        return "TRUE" if value else "FALSE"
    if isinstance(value, (int, float, Decimal)) and not isinstance(value, bool):
        return str(value)
    if isinstance(value, (list, tuple)):
        return "(" + ",".join(sql_literal(item) for item in value) + ")"
    escaped = str(value).replace("'", "''")
    return f"'{escaped}'"


def render_sql_params(sql, params=None):
    if params is None:
        return sql
    if not isinstance(params, (list, tuple)):
        params = (params,)
    parts = str(sql).split("%s")
    expected = len(parts) - 1
    if expected != len(params):
        raise ValueError(f"SQL 参数数量不匹配：需要 {expected} 个，实际 {len(params)} 个")

    rendered = [parts[0]]
    for value, part in zip(params, parts[1:]):
        rendered.append(sql_literal(value))
        rendered.append(part)
    return "".join(rendered)


def first_present(*values):
    for value in values:
        if value is not None and value != "":
            return value
    return None


def resolve_query_inputs(args, environ=None, login_token_func=None):
    environ = os.environ if environ is None else environ
    config = load_config(args.config)
    sql = load_sql(args.sql, args.sql_file)
    extra = dict(config.get("extra") or {})
    extra.update(load_extra_json(args.extra_json, args.extra_json_file))
    extra.update(parse_extra_fields(args.extra))

    endpoint = first_present(
        args.endpoint,
        environ.get("DV_EXECUTE_QUERY_URL"),
        config.get("endpoint"),
        config.get("url"),
        DEFAULT_ENDPOINT,
    )
    data_source_field = first_present(
        args.data_source_field,
        config.get("data_source_field"),
        config.get("dataSourceField"),
        DEFAULT_DATA_SOURCE_FIELD,
    )
    sql_field = first_present(
        args.sql_field,
        config.get("sql_field"),
        config.get("sqlField"),
        DEFAULT_SQL_FIELD,
    )
    timeout = first_present(args.timeout, config.get("timeout"), DEFAULT_TIMEOUT)
    token = resolve_auth_token(
        config,
        endpoint,
        int(timeout),
        explicit_token=args.token,
        environ=environ,
        login_token_func=login_token_func,
        config_path=args.config,
    )
    data_source_id = resolve_data_source_id(config, args.data_source_id)

    return {
        "endpoint": endpoint,
        "token": token,
        "timeout": int(timeout),
        "payload": build_payload(
            data_source_id=data_source_id,
            sql=sql,
            data_source_field=data_source_field,
            sql_field=sql_field,
            extra_fields=extra,
        ),
    }


def post_json(endpoint, token, payload, timeout=60):
    body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
    request = Request(
        endpoint,
        data=body,
        headers={
            "Authorization": normalize_token(token),
            "Content-Type": "application/json",
            "Accept": "application/json",
        },
        method="POST",
    )
    try:
        with open_request(request, timeout=timeout) as response:
            response_body = response.read().decode("utf-8")
    except HTTPError as exc:
        response_body = exc.read().decode("utf-8", errors="replace")
        message = f"HTTP {exc.code}: {response_body}"
        if exc.code == 401 and TOKEN_UPDATE_HINT not in message:
            message = f"{message}。{TOKEN_UPDATE_HINT}"
        raise QueryExecutionError(message) from exc
    except URLError as exc:
        raise QueryExecutionError(f"请求 executeQuery 接口失败: {exc.reason}") from exc

    try:
        return json.loads(response_body)
    except json.JSONDecodeError as exc:
        raise QueryExecutionError(f"接口返回的不是合法 JSON: {response_body[:500]}") from exc


def parse_response_payload(payload):
    if not isinstance(payload, dict):
        if isinstance(payload, list):
            return build_result(payload, raw=payload)
        raise QueryExecutionError(f"无法解析接口返回类型: {type(payload).__name__}")

    ensure_success(payload)
    rows_source = find_rows_source(payload)
    rows = normalize_rows(rows_source)
    return build_result(rows, raw=payload)


class DvCursor:
    def __init__(self, connection):
        self.connection = connection
        self.description = None
        self._rows = None
        self._closed = False

    def __enter__(self):
        return self

    def __exit__(self, exc_type, exc, tb):
        self.close()
        return False

    def execute(self, sql, params=None):
        if self._closed:
            raise DvProgrammingError("游标已关闭")
        prepared_sql = render_sql_params(str(sql).strip().rstrip(";"), params)
        if self._is_session_statement(prepared_sql):
            self.description = []
            self._rows = []
            return self

        result = self.connection.execute_sql(prepared_sql)
        columns = result.get("columns") or []
        self.description = [(column,) for column in columns]
        self._rows = [
            tuple(row.get(column) for column in columns)
            for row in result.get("rows", [])
        ]
        return self

    def fetchall(self):
        if self._rows is None:
            raise DvProgrammingError("execute() 尚未执行")
        return list(self._rows)

    def fetchone(self):
        if self._rows is None:
            raise DvProgrammingError("execute() 尚未执行")
        return self._rows[0] if self._rows else None

    def close(self):
        self._closed = True

    @staticmethod
    def _is_session_statement(sql):
        return bool(re_match_session_statement(sql))


def re_match_session_statement(sql):
    lowered = str(sql or "").strip().lower()
    return lowered.startswith(("set search_path", "begin", "commit", "rollback"))


class DvConnection:
    def __init__(
        self,
        data_source_id,
        endpoint,
        token,
        timeout=DEFAULT_TIMEOUT,
        data_source_field=DEFAULT_DATA_SOURCE_FIELD,
        sql_field=DEFAULT_SQL_FIELD,
        extra_fields=None,
        post_json_func=None,
        token_refresh_func=None,
    ):
        self.data_source_id = data_source_id
        self.endpoint = endpoint
        self.token = token
        self.timeout = int(timeout)
        self.data_source_field = data_source_field
        self.sql_field = sql_field
        self.extra_fields = dict(extra_fields or {})
        self.post_json_func = post_json_func or post_json
        self.token_refresh_func = token_refresh_func
        self.closed = False

    def cursor(self):
        if self.closed:
            raise DvProgrammingError("连接已关闭")
        return DvCursor(self)

    def execute_sql(self, sql):
        payload = build_payload(
            self.data_source_id,
            sql,
            data_source_field=self.data_source_field,
            sql_field=self.sql_field,
            extra_fields=self.extra_fields,
        )
        for attempt in range(2):
            try:
                response_payload = self.post_json_func(
                    self.endpoint,
                    self.token,
                    payload,
                    timeout=self.timeout,
                )
                return parse_response_payload(response_payload)
            except QueryExecutionError as exc:
                if attempt == 0 and self.token_refresh_func and is_auth_token_invalid_error(message=str(exc)):
                    self.token = self.token_refresh_func()
                    continue
                raise

    def commit(self):
        return None

    def rollback(self):
        return None

    def close(self):
        self.closed = True


def resolve_connection_config(config_path=None, source_name=None, environ=None, login_token_func=None):
    environ = os.environ if environ is None else environ
    config = load_config(config_path)
    extra = dict(config.get("extra") or {})
    endpoint = first_present(
        environ.get("DV_EXECUTE_QUERY_URL"),
        config.get("endpoint"),
        config.get("url"),
        DEFAULT_ENDPOINT,
    )
    data_source_field = first_present(
        config.get("data_source_field"),
        config.get("dataSourceField"),
        DEFAULT_DATA_SOURCE_FIELD,
    )
    sql_field = first_present(config.get("sql_field"), config.get("sqlField"), DEFAULT_SQL_FIELD)
    timeout = first_present(config.get("timeout"), DEFAULT_TIMEOUT)
    token = resolve_auth_token(
        config,
        endpoint,
        int(timeout),
        environ=environ,
        login_token_func=login_token_func,
        config_path=config_path,
    )
    return {
        "endpoint": endpoint,
        "token": token,
        "timeout": int(timeout),
        "data_source_field": data_source_field,
        "sql_field": sql_field,
        "extra_fields": extra,
        "data_source_id": resolve_data_source_id_with_discovery(
            config,
            source_name,
            endpoint,
            token,
            timeout=timeout,
        ),
    }


def connect_data_source(
    source_name,
    config_path=None,
    post_json_func=None,
    environ=None,
    login_token_func=None,
):
    resolved = resolve_connection_config(
        config_path,
        source_name,
        environ=environ,
        login_token_func=login_token_func,
    )
    config = load_config(config_path)
    login_config = resolve_login_config(config, environ=environ)

    def refresh_token():
        current_config = load_config(config_path)
        return resolve_auth_token(
            current_config,
            resolved["endpoint"],
            resolved["timeout"],
            environ=environ,
            login_token_func=login_token_func,
            force_refresh=True,
            config_path=config_path,
        )

    return DvConnection(
        resolved["data_source_id"],
        resolved["endpoint"],
        resolved["token"],
        timeout=resolved["timeout"],
        data_source_field=resolved["data_source_field"],
        sql_field=resolved["sql_field"],
        extra_fields=resolved["extra_fields"],
        post_json_func=post_json_func,
        token_refresh_func=refresh_token if login_config else None,
    )


def ensure_success(payload):
    success = payload.get("success")
    if success is False:
        raise QueryExecutionError(extract_error_message(payload))
    if success is True:
        return

    code = payload.get("code")
    if code not in (None, 0, "0", 200, "200"):
        raise QueryExecutionError(extract_error_message(payload))


def extract_error_message(payload):
    message = find_error_message(payload)
    if not message:
        message = json.dumps(payload, ensure_ascii=False)[:500]
    if is_token_expired_error(payload, message) and TOKEN_UPDATE_HINT not in message:
        message = f"{message}。{TOKEN_UPDATE_HINT}"
    return message


def find_error_message(value):
    if isinstance(value, dict):
        for key in ERROR_MESSAGE_KEYS:
            message = value.get(key)
            if message:
                return str(message)
        for nested_value in value.values():
            message = find_error_message(nested_value)
            if message:
                return message
    elif isinstance(value, list):
        for item in value:
            message = find_error_message(item)
            if message:
                return message
    return ""


def is_token_expired_error(payload, message=""):
    text = f"{message} {json.dumps(payload, ensure_ascii=False, default=str)}".lower()
    return any(marker in text for marker in TOKEN_EXPIRED_MARKERS)


def is_auth_token_invalid_error(payload=None, message=""):
    text = str(message or "")
    return "HTTP 401" in text or is_token_expired_error(payload or {}, text)


def find_rows_source(payload):
    for key in ROW_LIST_KEYS:
        if key in payload:
            return payload

    for key in CONTAINER_KEYS:
        value = payload.get(key)
        if isinstance(value, list):
            return value
        if isinstance(value, dict):
            nested = find_rows_source(value)
            if nested is not None:
                return nested

    return payload.get("data", payload)


def normalize_rows(source):
    if source is None:
        return []
    if isinstance(source, list):
        return normalize_row_list(source)
    if isinstance(source, dict):
        if has_columns_and_rows(source):
            return rows_from_columns(source)
        for key in ROW_LIST_KEYS:
            value = source.get(key)
            if isinstance(value, list):
                return normalize_row_list(value)
        return [source]
    raise QueryExecutionError(f"无法解析结果行类型: {type(source).__name__}")


def has_columns_and_rows(source):
    return "columns" in source and "rows" in source and isinstance(source["rows"], list)


def normalize_row_list(rows):
    if not rows:
        return []
    if all(isinstance(row, dict) for row in rows):
        return rows
    if all(not isinstance(row, (dict, list, tuple)) for row in rows):
        return [{"value": row} for row in rows]
    raise QueryExecutionError("结果行不是对象；请确认接口是否返回 columns + rows 结构")


def rows_from_columns(source):
    columns = normalize_columns(source["columns"])
    rows = []
    for row in source["rows"]:
        if isinstance(row, dict):
            rows.append(row)
            continue
        if not isinstance(row, (list, tuple)):
            raise QueryExecutionError("columns + rows 结构中的 row 必须是数组或对象")
        rows.append({column: row[idx] if idx < len(row) else None for idx, column in enumerate(columns)})
    return rows


def normalize_columns(columns):
    normalized = []
    for idx, column in enumerate(columns):
        if isinstance(column, str):
            normalized.append(column)
        elif isinstance(column, dict):
            normalized.append(
                str(
                    column.get("name")
                    or column.get("field")
                    or column.get("key")
                    or column.get("columnName")
                    or f"column_{idx + 1}"
                )
            )
        else:
            normalized.append(str(column))
    return normalized


def build_result(rows, raw=None):
    columns = infer_columns(rows)
    return {
        "row_count": len(rows),
        "columns": columns,
        "rows": rows,
        "raw": raw,
    }


def infer_columns(rows):
    columns = []
    seen = set()
    for row in rows:
        if not isinstance(row, dict):
            continue
        for column in row.keys():
            if column not in seen:
                seen.add(column)
                columns.append(column)
    return columns


def write_result(result, output_path=None, output_format="json"):
    text = render_result(result, output_format)
    if output_path:
        path = Path(output_path)
        path.parent.mkdir(parents=True, exist_ok=True)
        encoding = "utf-8-sig" if output_format == "csv" else "utf-8"
        path.write_text(text, encoding=encoding)
    else:
        print(text)


def render_result(result, output_format):
    if output_format == "json":
        return json.dumps(result, ensure_ascii=False, indent=2, default=str)
    if output_format == "csv":
        return render_csv(result)
    if output_format == "md":
        return render_markdown(result)
    raise ValueError(f"不支持的输出格式: {output_format}")


def render_csv(result):
    import io

    output = io.StringIO()
    writer = csv.DictWriter(output, fieldnames=result.get("columns") or [])
    writer.writeheader()
    for row in result.get("rows", []):
        writer.writerow(row)
    return output.getvalue()


def render_markdown(result):
    columns = result.get("columns") or []
    rows = result.get("rows") or []
    if not columns:
        return f"row_count: {len(rows)}\n"
    lines = [
        "| " + " | ".join(columns) + " |",
        "| " + " | ".join("---" for _ in columns) + " |",
    ]
    for row in rows:
        values = [markdown_cell(row.get(column, "")) for column in columns]
        lines.append("| " + " | ".join(values) + " |")
    lines.append("")
    lines.append(f"row_count: {len(rows)}")
    return "\n".join(lines)


def markdown_cell(value):
    text = "" if value is None else str(value)
    return text.replace("|", "\\|").replace("\n", " ")


def can_refresh_config_token(args, environ=None):
    environ = os.environ if environ is None else environ
    if first_present(args.token, environ.get("DV_API_TOKEN")):
        return False
    login_config = resolve_login_config(load_config(args.config), environ=environ)
    return bool(login_config.get("username") or login_config.get("password"))


def execute_query(args, environ=None, login_token_func=None, post_json_func=None):
    environ = os.environ if environ is None else environ
    post_func = post_json_func or post_json
    resolved = resolve_query_inputs(args, environ=environ, login_token_func=login_token_func)
    for attempt in range(2):
        try:
            response_payload = post_func(
                resolved["endpoint"],
                resolved["token"],
                resolved["payload"],
                timeout=resolved["timeout"],
            )
            return parse_response_payload(response_payload)
        except QueryExecutionError as exc:
            if attempt == 0 and can_refresh_config_token(args, environ) and is_auth_token_invalid_error(message=str(exc)):
                resolved["token"] = resolve_auth_token(
                    load_config(args.config),
                    resolved["endpoint"],
                    resolved["timeout"],
                    environ=environ,
                    login_token_func=login_token_func,
                    force_refresh=True,
                    config_path=args.config,
                )
                continue
            raise


def build_arg_parser():
    parser = argparse.ArgumentParser(description="通过 DV datasource executeQuery API 执行 SQL")
    parser.add_argument("--config", default=str(DEFAULT_CONFIG_PATH), help="配置文件路径")
    parser.add_argument("--data-source-id", "--database", required=True, help="目标数据源 ID/编码")
    parser.add_argument("--sql", help="要执行的 SQL")
    parser.add_argument("--sql-file", help="包含 SQL 的文件路径")
    parser.add_argument("--endpoint", default=None, help=f"接口地址，默认 {DEFAULT_ENDPOINT}")
    parser.add_argument("--token", default=None, help="API token；优先建议使用 DV_API_TOKEN")
    parser.add_argument("--data-source-field", default=None, help="请求体中的数据源字段名")
    parser.add_argument("--sql-field", default=None, help="请求体中的 SQL 字段名")
    parser.add_argument("--extra", action="append", default=[], help="追加请求字段，格式 key=value，可重复")
    parser.add_argument("--extra-json", help="追加请求字段 JSON 对象")
    parser.add_argument("--extra-json-file", help="追加请求字段 JSON 文件")
    parser.add_argument("--timeout", type=int, default=None, help="请求超时时间，单位秒")
    parser.add_argument("--format", choices=("json", "csv", "md"), default="json", help="输出格式")
    parser.add_argument("--output", help="输出文件；不传则输出到 stdout")
    return parser


def main(argv=None):
    parser = build_arg_parser()
    args = parser.parse_args(argv)
    try:
        result = execute_query(args)
        write_result(result, args.output, args.format)
        if args.output:
            print(f"写出 {result['row_count']} 行: {args.output}")
        return 0
    except Exception as exc:
        print(f"执行失败: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
