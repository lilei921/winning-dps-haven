#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
指标 SQL 生成器 - 增强版
实时从数据库读取标准抽取逻辑，生成指标各层计算 SQL
"""

import argparse
import json
import os
import re
import subprocess
import sys
import time
from collections import Counter, defaultdict
from datetime import date, datetime

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
REPO_DIR = os.path.abspath(os.path.join(BASE_DIR, '..', '..'))
SKILL_DIR = os.path.dirname(BASE_DIR)
DV_EXECUTOR_SCRIPTS = BASE_DIR
if DV_EXECUTOR_SCRIPTS not in sys.path:
    sys.path.insert(0, DV_EXECUTOR_SCRIPTS)

from execute_query import connect_data_source

APP_INDICATOR_FETCHER_SCRIPTS = BASE_DIR
if APP_INDICATOR_FETCHER_SCRIPTS not in sys.path:
    sys.path.insert(0, APP_INDICATOR_FETCHER_SCRIPTS)

import query_table_lists as app_indicator_table_fetcher
import query_indicator_definitions as indicator_definition_fetcher

# 标准格式抽取逻辑导出文件路径；默认生成不读取该快照。
EXTRACT_STANDARD_JSON = os.path.join(BASE_DIR, 'ODR-extract-standard.json')
INDICATORS_LIST_JSON = os.path.join(BASE_DIR, 'indicators-list.json')
MEMORY_SQL_ALL = os.path.join(BASE_DIR, 'indicator-sql-all.md')
DATAFACTORY_OLD_JOB_SQL_DIR = os.path.join(SKILL_DIR, 'datafactory_old_job')
DATAFACTORY_OLD_JOB_CONFIG_PATH = os.path.join(SKILL_DIR, 'config', 'datafactory_old_job.json')
DATAFACTORY_OLD_JOB_REFRESH_TIMEOUT_SECONDS = 300
DATAFACTORY_OLD_JOB_LAST_REFRESH_ERROR = ''
DATAFACTORY_OLD_JOB_REFRESH_FAILURE_BY_TABLE = {}
DATAFACTORY_OLD_JOB_SOURCE_SQL_MAP_CACHE = {}
DEFAULT_SOURCE_SQL_DIR = os.path.join(SKILL_DIR, 'source_sql')
DATAFACTORY_JOB_RELATIONS_CACHE_FILENAME = 'datafactory_job_relations.json'
DATAFACTORY_SYNC_JOB_SUFFIXES = ('定时同步', '同步')
DATAFACTORY_CHILD_JOB_VERSION_SUFFIX_PATTERN = re.compile(r'_(?:5[0-9X]|60)$', re.IGNORECASE)
DATAFACTORY_CHILD_JOB_DESCRIPTION_SUFFIX_PATTERN = re.compile(r'^([A-Za-z][A-Za-z0-9_]*)(?:[-_ ]?[\u4e00-\u9fff].*)$')
# 父作业选择优先级（数字越小越优先）：
#   0 = 机构化作业（父作业名带 _60，如「急诊医学专业_60」）
#   1 = 其它普通作业
#   2 = WN_DataUpLoad- 前缀的通用兜底作业
# 同一张 HDW 表常同时命中通用作业与机构化作业，机构化版本才是目标环境的真实口径。
DATAFACTORY_FALLBACK_PARENT_JOB_PREFIX = 'WN_DataUpLoad-'
DATAFACTORY_ORG_PARENT_JOB_SUFFIX_PATTERN = re.compile(r'_60$', re.IGNORECASE)
# 逐字符扫描 SQL 时必须用 pattern.match(text, pos) 而不是 re.match(pattern, text[i:])，
# 后者会把标识符内部的 and/or/from 当成关键字（例如 is_ed_doctor -> is_ed_doct OR）。
SQL_FROM_KEYWORD_RE = re.compile(r'\bFROM\b', re.IGNORECASE)
SQL_SELECT_KEYWORD_RE = re.compile(r'\bSELECT\b', re.IGNORECASE)
SQL_BETWEEN_KEYWORD_RE = re.compile(r'\bBETWEEN\b', re.IGNORECASE)
SQL_AND_KEYWORD_RE = re.compile(r'\bAND\b', re.IGNORECASE)
SQL_BOOLEAN_CONNECTOR_RE = re.compile(r'\b(AND|OR)\b', re.IGNORECASE)
SQL_CLAUSE_KEYWORDS_RE = re.compile(r'\b(GROUP\s+BY|HAVING|ORDER\s+BY)\b', re.IGNORECASE)
SQL_CREATE_INDEX_RE = re.compile(r'\bCREATE\s+(?:UNIQUE\s+)?INDEX\b', re.IGNORECASE)
DV_CONFIG_PATH = os.path.join(SKILL_DIR, 'config', 'dv_datasource.json')
APP_INDICATOR_CONFIG_PATH = os.path.join(SKILL_DIR, 'config', 'dv_datasource.json')
METADATA_DB_CONFIG_PATH = os.path.join(SKILL_DIR, 'config', 'metadata_datasource.json')
APP_INDICATOR_EXTRACT_LOGIC_CACHE = os.path.join(
    SKILL_DIR,
    'output',
    'app_indicator_extract_logic.json',
)
APP_INDICATOR_SOURCE_LAYERS = ('ADS', 'DWS', 'DIM')
APP_INDICATOR_FETCH_FAILURE_BY_TABLE = {}
INCREMENT_PLACEHOLDERS = (
    '@ETL_INCREMENT_FIELD',
    '@INCREMENTTIME',
    '${TIMESTAMP}',
    '${LOWERBOUND}',
    '${UPPERBOUND}',
    '@START_TIME',
    '@END_TIME',
)
QUERY_SCOPE_FILTER_PLACEHOLDERS = ('@HOSPITAL_KEY', '@HOSPITAL_SOID', '@PC_HOSP_SCOPE_SOID')
# DataFactory 旧作业脚本里的 ${...} 是**平台作业运行时变量**，由 DataFactory
# 调度器在跑作业时替换。生成器不负责替换，也不该因为它们还在就拦下生成。
#
# 但要区分两类：
#   - 增量时间边界（${lowerbound}/${upperbound}/${timestamp}）留着等于漏了增量过滤，
#     会让交付的 SQL 口径失真 —— 仍然必须拦。
#   - 编码类（院区/机构/医院编码）只是常量占位，平台跑作业时会填对 —— 放行。
DATAFACTORY_RUNTIME_TEMPLATE_VARIABLES = {
    'YQDM_5XHIS',
    'YQDM_ZLHIS',
    'JGDM_ZLHIS',
    'HOSPITAL_SOID',
    'HOSIPTIAL_SOID',
}
DATAFACTORY_INCREMENT_TEMPLATE_VARIABLES = {
    'LOWERBOUND',
    'UPPERBOUND',
    'TIMESTAMP',
    'QCTAG_INCREMENT_TIME',
}
QUERY_TIME_FILTER_PLACEHOLDERS = ('@KSSJ', '@JSSJ')
ADS_QUERY_SCOPE_GROUP_FIELDS = {
    'DEPT_KEY',
    'HOSPITAL_KEY',
    'HOSPITAL_SOID',
    'HOSP_SCOPE_SOID',
    'TIME_KEY',
}
CURRENT_DATE_INCREMENT_PATTERN = r'>=\s*CURRENT_DATE\b'
INDICATOR_CODE_PATTERN = re.compile(r'[A-Z]{2,5}\d{6,12}(?:_\d+)?', re.IGNORECASE)
ORG_KEY_JOIN_FIELDS = ('HOSP_SCOPE_SOID', 'HOSPITAL_SOID', 'SYS_SOID')
# ADS 表里的“指标分量”字段在 DWS 基表里往往没有同名同义字段，需要显式投影规则。
# 这些 QTY 字段在 ADS 里是按报告去重后的窗口 CASE（ROW_NUMBER + MAX(flag) OVER）；
# DWS 基表本身已是一报告一行，因此等价为对 flag 取 1/0 后求和。
DWS_MEASURE_FIELD_PROJECTION_RULES = {
    'ADS_MEDTECH_LIS_QC_REPORT_D': {
        'INCORRECT_RPT_QTY': 'CASE WHEN INCORRECT_RPT_FLAG = 1 THEN 1 ELSE 0 END',
        'MEDTECH_RPT_QTY': 'CASE WHEN MEDTECH_RPT_ID IS NOT NULL THEN 1 ELSE 0 END',
        'CRITICAL_RPT_QTY': 'CASE WHEN CRITICAL_FLAG = 1 THEN 1 ELSE 0 END',
        'CRITICAL_CIRCULATE_ONTIME_QTY': 'CASE WHEN CV_REPORT_ONTIME_ITEM_FLAG = 1 THEN 1 ELSE 0 END',
        'CRITICAL_CIRCULATE_QTY': 'CASE WHEN CRITICAL_CIRCULATE_FLAG = 1 THEN 1 ELSE 0 END',
    },
}
# 个别 ADS 表的 TIME_KEY 是日期快照（WNBI_DATE(真实时间字段)），DWS 时间过滤要保留该包装。
DWS_TIME_FILTER_EXPRESSION_RULES = {
    'ADS_MEDTECH_LIS_QC_REPORT_D': 'WNBI_DATE({alias}.PUBLISH_AT)',
    'ADS_THR_PDT_CYCLE_D': (
        'WNBI_DATE(COALESCE({alias}.PD_EXIT_AT, {alias}.LAST_PD_AT, {alias}.PD_START_AT))'
    ),
    # 药事指标按住院就诊的出院时间过滤（INP_ENC 在渲染后会归一成表名）。
    'ADS_PHM_IPX_USE_D': 'WNBI_DATE(DWS_INP_ENCOUNTER_D.DISCHARGED_FROM_HOSPITAL_AT)',
}
IGNORABLE_WNBI_WRAPPER_FUNCTIONS = {
    'WNBI_CONCAT',
    'WNBI_DATE',
    'WNBI_DATE_ADD',
    'WNBI_DATETIME',
    'WNBI_DAYDIFF',
    'WNBI_GENERATE_SNAPSHOT_DATASET',
    'WNBI_HDWFLAG_TOBOOL',
    'WNBI_HOUR',
    'WNBI_HOURDIFF',
    'WNBI_LEFT',
    'WNBI_LEN',
    'WNBI_MINUTE',
    'WNBI_MINUTEDIFF',
    'WNBI_MONTH_FIRST',
    'WNBI_MONTHDIFF',
    'WNBI_MONTHS',
    'WNBI_NEXTVAL',
    'WNBI_QUARTER_FIRST',
    'WNBI_RIGHT',
    'WNBI_STRING_AGG',
    'WNBI_SUBSTR',
    'WNBI_TO_CHAR',
    'WNBI_TRIM',
    'WNBI_WEEK_FIRST',
    'WNBI_WEEKDAY',
    'WNBI_WEEKS',
    'WNBI_YEAR_FIRST',
    'WNBI_YEARDIFF',
    'WNBI_YEARS',
}
WNBI_CURRENT_TIME_FUNCTIONS = {'WNBI_CURRENT_DATE', 'WNBI_NOW'}
UNIQUE_FIELD_FALLBACK_FUNCTIONS = {'COALESCE'}
APP_INDICATOR_TABLE_RAW_SOURCE_SQL_KEYS = ('tableDataSql', 'allDataSql', 'dataInsertSql')
PROVEN_DATAFACTORY_HDW_TABLE_ALIASES = {
    # 临床检验 DWS source_sql 使用 MEDTECH_LIS_REPORT 作为报告 HDW 表，
    # 旧 DataFactory 子作业的可交付目标表名为 MEDTECH_LIS_QCTAG_RPT。
    'MEDTECH_LIS_REPORT': ('MEDTECH_LIS_QCTAG_RPT',),
}
KNOWN_VIEW_SOURCE_SQL = {
    'V_BADM': """SELECT mp.src_id,
    mp.src_code,
    mp.dict_table_name,
    mp.is_del::integer AS is_del,
    s.sys_code AS src_sys_name,
    o.org_id AS src_org_code,
    mp.target_id,
    mp.target_code,
    mp.target_name
FROM public.basedata_master_data_mapping mp
JOIN public.basedata_code_system_x_org o
    ON o.code_system_id::text = mp.src_code_system_id::text
JOIN public.basedata_code_system_x_sys s
    ON s.code_system_id::text = mp.src_code_system_id::text
    AND mp.is_del::text = '0'::text
    AND o.is_del::text = '0'::text
    AND s.is_del::text = '0'::text;""",
}
DIMENSION_KEY_CODE_TABLES = {
    'DIM_ENCOUNTER_TYPE': {
        'data_source': 'odr60',
        'table_ref': 'odr60.dim_encounter_type',
        'key_field': 'ENCOUNTER_TYPE_KEY',
        'code_field': 'ENCOUNTER_TYPE_CODE',
    },
    'DIM_ANES': {
        'data_source': 'odr60',
        'table_ref': 'odr60.dim_anes',
        'key_field': 'ANES_KEY',
        'code_field': 'ANES_NO',
    },
    'DIM_OPER_GRADE': {
        'data_source': 'odr60',
        'table_ref': 'odr60.dim_oper_grade',
        'key_field': 'OPER_GRADE_KEY',
        'code_field': 'OPER_GRADE_NO',
    },
}
IGNORABLE_DIMENSION_JOIN_TABLES_WITHOUT_FILTERS = {
    'DIM_ANES',
    'DIM_ENCOUNTER_TYPE',
    'DIM_DEPT',
    'DIM_DOCTOR',
    'DIM_DRGS_RISK_LVL',
    'DIM_HEALING_GRADE',
    'DIM_HOSP_DISCHARGED_WAY',
    'DIM_HOSPITAL',
    'DIM_OPER_INCISION_GRADE',
    'DIM_OPER_GRADE',
    'DIM_OPER_TYPE',
    'DIM_DRGS_DICT_TYPE',
    'DIM_WARD',
}
DIMENSION_CODE_VALUE_CACHE = {}
CURRENT_DB_CONFIG = {}
ODS_UNAVAILABLE_SOURCE_SKIP_STATUS = 'ODS源表测试库不可用，ODS层不生成'
UNTRACEABLE_PUBLIC_QCTAG_ODS_SKIP_STATUS = 'HDW质控结果源不可追溯，ODS层不生成'
NON_EXECUTABLE_TEST_ODS_SCHEMAS = {
    'ACIS',
    'CIS56_TEST',
    'WIN60_994494',
}
DEFAULT_METADATA_DB_CONNECTION = {
    'host': '127.0.0.1',
    'port': 5432,
    'user': 'postgres',
    'password': '',
    'database': 'HOSPITAL_CUBEDB',
    'schema': 'odr60',
}


class UntraceableTimeFieldError(ValueError):
    """时间过滤追溯到默认时间表达式，不能安全生成下一层脚本。"""


class LayerGenerationSkip(Exception):
    """某一层按规则无需生成计算 SQL。"""

    def __init__(self, layer, message):
        super().__init__(message)
        self.layer = str(layer or '').strip().upper()
        self.message = str(message or '').strip()


def default_postgres_connector(**kwargs):
    try:
        import psycopg

        return psycopg.connect(**kwargs)
    except ImportError:
        try:
            import psycopg2

            return psycopg2.connect(**kwargs)
        except ImportError as exc:
            raise RuntimeError("缺少 PostgreSQL 驱动，无法通过 ODR 数据源配置查询指标相关信息") from exc


def default_doris_connector(**kwargs):
    try:
        import pymysql

        return pymysql.connect(**kwargs)
    except ImportError as exc:
        raise RuntimeError("缺少 Doris 驱动 PyMySQL，无法通过 ODR 数据源配置查询指标相关信息") from exc


def parse_bool_config(value, default=True):
    if value is None:
        return default
    if isinstance(value, bool):
        return value
    text = str(value).strip().lower()
    if text in {'0', 'false', 'no', 'off', 'disabled', '否'}:
        return False
    if text in {'1', 'true', 'yes', 'on', 'enabled', '是'}:
        return True
    return bool(value)


def normalize_metadata_source(source):
    source = dict(source or {})
    db_type = str(source.get('db_type') or source.get('dbType') or source.get('type') or 'postgresql').lower()
    return {
        'db_type': db_type,
        'host': str(source.get('host') or '').strip(),
        'port': int(source.get('port') or (9030 if db_type == 'doris' else 5432)),
        'database': str(source.get('database') or source.get('dbname') or ''),
        'username': str(source.get('username') or source.get('user') or ''),
        'password': str(source.get('password') or ''),
        'schema': str(source.get('schema') or 'odr60'),
        'connect_timeout': int(source.get('connect_timeout') or source.get('connectTimeout') or 10),
        'sslmode': str(source.get('sslmode') or ''),
        'enabled': parse_bool_config(source.get('enabled'), default=True),
    }


def postgres_connect_kwargs_from_source(source):
    normalized = normalize_metadata_source(source)
    if normalized['db_type'] != 'postgresql':
        raise ValueError("ODR 数据源暂只支持 postgresql")
    if not normalized['enabled']:
        raise ValueError("ODR 数据源已禁用，无法查询指标相关信息")
    missing = [key for key in ('host', 'database', 'username') if not normalized.get(key)]
    if missing:
        raise ValueError(f"ODR 数据源缺少必要配置: {', '.join(missing)}")
    kwargs = {
        'host': normalized['host'],
        'port': normalized['port'],
        'dbname': normalized['database'],
        'user': normalized['username'],
        'password': normalized['password'],
        'connect_timeout': normalized['connect_timeout'],
    }
    if normalized['sslmode']:
        kwargs['sslmode'] = normalized['sslmode']
    if normalized['schema']:
        kwargs['options'] = f"-c search_path={normalized['schema']}"
    return kwargs


def doris_connect_kwargs_from_source(source):
    normalized = normalize_metadata_source(source)
    if normalized['db_type'] != 'doris':
        raise ValueError("ODR 数据源不是 doris")
    if not normalized['enabled']:
        raise ValueError("ODR 数据源已禁用，无法查询指标相关信息")
    missing = [key for key in ('host', 'database', 'username') if not normalized.get(key)]
    if missing:
        raise ValueError(f"ODR 数据源缺少必要配置: {', '.join(missing)}")
    return {
        'host': normalized['host'],
        'port': normalized['port'],
        'database': normalized['database'],
        'user': normalized['username'],
        'password': normalized['password'],
        'connect_timeout': normalized['connect_timeout'],
        'charset': 'utf8mb4',
    }


def load_metadata_source_from_config(config_path, source_name='odr'):
    with open(config_path, 'r', encoding='utf-8') as f:
        data = json.load(f)
    source_key = source_name or data.get('metadata_source') or 'odr'
    sources = data.get('data_sources') if isinstance(data, dict) else {}
    if isinstance(sources, dict) and source_key in sources:
        return sources[source_key]
    if isinstance(data, dict) and source_key in data:
        return data[source_key]
    raise ValueError(f"元数据配置中缺少 {source_key} 数据源")


def metadata_source_from_cli_config(db_config):
    config = db_config or {}
    defaults = DEFAULT_METADATA_DB_CONNECTION
    return {
        'db_type': 'postgresql',
        'host': config.get('host') or defaults['host'],
        'port': config.get('port') or defaults['port'],
        'database': config.get('database') or defaults['database'],
        'username': config.get('username') or config.get('user') or defaults['user'],
        'password': config.get('password') or defaults['password'],
        'schema': config.get('schema') or defaults['schema'],
        'connect_timeout': config.get('connect_timeout') or config.get('timeout') or 10,
        'sslmode': config.get('sslmode') or '',
        'enabled': True,
    }


def connect_direct_metadata_db(source):
    normalized = normalize_metadata_source(source)
    if normalized['db_type'] == 'postgresql':
        return default_postgres_connector(**postgres_connect_kwargs_from_source(normalized))
    if normalized['db_type'] == 'doris':
        return default_doris_connector(**doris_connect_kwargs_from_source(normalized))
    raise ValueError(f"ODR 数据源类型不支持: {normalized['db_type']}")


def connect_metadata_db(db_config):
    config = db_config or {}
    if config.get('metadata_db_disabled'):
        raise RuntimeError(
            '当前环境 ODR 元数据直连已禁用，不能查询 app_caliber_public；'
            '请启用当前环境 ODR 数据源后重新生成'
        )
    metadata_config = config.get('metadata_db_config')
    if metadata_config:
        source = load_metadata_source_from_config(metadata_config, config.get('metadata_source') or 'odr')
    elif os.path.exists(METADATA_DB_CONFIG_PATH):
        source = load_metadata_source_from_config(METADATA_DB_CONFIG_PATH, config.get('metadata_source') or 'odr')
    else:
        source = metadata_source_from_cli_config(config)
    return connect_direct_metadata_db(source)


def fetch_metadata_rows(sql, params=None, db_config=None):
    conn = None
    cursor = None
    try:
        conn = connect_metadata_db(db_config or CURRENT_DB_CONFIG)
        cursor = conn.cursor()
        if params is None:
            cursor.execute(sql)
        else:
            cursor.execute(sql, params)
        rows = cursor.fetchall()
        description = getattr(cursor, 'description', None) or []
        columns = [getattr(column, 'name', None) or column[0] for column in description]
        if columns:
            return [
                dict(zip(columns, row)) if not isinstance(row, dict) else row
                for row in rows
            ]
        return rows
    finally:
        if cursor is not None:
            try:
                cursor.close()
            except Exception:
                pass
        if conn is not None:
            conn.close()


def is_dv_token_expired_error(error):
    """判断异常是否为 DV token 过期/鉴权失败。"""
    message = str(error or '').lower()
    return any(
        marker in message
        for marker in (
            'token已经过期',
            'token expired',
            'http 401',
            ' 401',
            'unauthorized',
        )
    )


def normalize_extract_source_sql(source_sql):
    """规范化历史抽取 SQL 中可证明的语法瑕疵。"""
    if not source_sql:
        return source_sql

    scope_subquery_pattern = re.compile(
        r'\bIN\s*\(?\s*select\s+'
        r'(?P<body>'
        r'dim_hospital_scope\.hosp_scope_soid\s+'
        r'from\s+dim_hospital_scope\s+dim_hospital_scope\s+'
        r'where\s+dim_hospital_scope\.is_current\s*=\s*1'
        r')\s*\)?'
        r'(?=\s+(?:AND|OR)\s+[A-Z_][A-Z0-9_]*\.|\s*(?:GROUP\s+BY|HAVING|ORDER\s+BY|UNION|;|$|\)))',
        re.IGNORECASE,
    )

    def replace_scope_subquery(match):
        body = re.sub(r'\s+', ' ', match.group('body')).strip()
        return f"IN (select {body})"

    return scope_subquery_pattern.sub(replace_scope_subquery, source_sql)


def is_usable_source_sql(source_sql):
    """判断 appIndicator 返回内容是否是真正可解析的 SQL。"""
    if hasattr(app_indicator_table_fetcher, 'is_usable_sql'):
        return app_indicator_table_fetcher.is_usable_sql(source_sql)
    if not isinstance(source_sql, str):
        return False
    compact = re.sub(r'[\s;]+', ' ', source_sql.strip()).strip().upper()
    return bool(compact) and not all(part == 'NULL' for part in compact.split())


def extract_table_list_raw_source_sql(raw):
    """从表清单行 raw 中提取保底抽取逻辑。"""
    if not isinstance(raw, dict):
        return '', ''
    for key in APP_INDICATOR_TABLE_RAW_SOURCE_SQL_KEYS:
        value = raw.get(key)
        if is_usable_source_sql(value):
            return str(value).strip(), f'table_list_raw.{key}'
    insert_sql = raw.get('tableDataInsertSql')
    select_sql = raw.get('tableDataSelectSql')
    if is_usable_source_sql(insert_sql) and is_usable_source_sql(select_sql):
        return f"{str(insert_sql).strip()}\n{str(select_sql).strip()}", 'table_list_raw.tableDataInsertSql+tableDataSelectSql'
    return '', ''


def validate_caliber_code(caliber_code):
    """验证指标口径代码格式"""
    if not caliber_code:
        raise ValueError("指标口径代码不能为空")
    if len(caliber_code) > 50:
        raise ValueError("指标口径代码长度不能超过50个字符")
    # 允许字母、数字、下划线
    if not re.match(r'^[A-Za-z0-9_]+$', caliber_code):
        raise ValueError("指标口径代码只能包含字母、数字和下划线")


def extract_clean_field_name(field_expression):
    """从字段表达式提取干净的字段名
    例如: "REGISTER_PERSON_QTY ELSE 0 END ) REGISTER_PERSON_QTY" -> "REGISTER_PERSON_QTY"
    """
    if not field_expression:
        return ''
    
    # 尝试提取纯字段名（大写字母、下划线、数字）
    import re
    # 匹配连续的字段名模式
    matches = re.findall(r'\b[A-Z_][A-Z0-9_]*\b', field_expression.upper())
    if matches:
        # 返回最后一个看起来像字段名的部分（通常是最具体的）
        for match in reversed(matches):
            if len(match) > 3 and not match.startswith(('SUM', 'COUNT', 'MAX', 'MIN', 'AVG')):
                return match
        # 如果没有找到合适的，返回第一个
        return matches[0]
    
    return field_expression.strip()


def extract_select_from_source_sql(source_sql):
    """从source_sql中提取SELECT语句部分
    处理格式：INSERT INTO ... SELECT ... 或 NULL\n\nINSERT INTO ... SELECT ...
    """
    if not source_sql:
        return ''
    
    # 转换为大写以便查找
    sql_upper = source_sql.upper()
    
    # 查找 SELECT 关键字的位置
    select_pos = sql_upper.find('SELECT')
    if select_pos == -1:
        return ''
    
    # 返回 SELECT 及之后的部分
    return source_sql[select_pos:].strip()


def iter_insert_select_matches(source_sql):
    """遍历 INSERT INTO target_table (...) SELECT 的匹配项。"""
    if not source_sql:
        return []

    pattern = (
        r'\bINSERT\s+INTO\s+(?:@?\w+\.)?([A-Z_][A-Z0-9_]*)\s*'
        r'(?:\((.*?)\)\s*)?SELECT\b'
    )
    return list(re.finditer(pattern, source_sql, re.IGNORECASE | re.DOTALL))


def find_insert_select_match(source_sql, target_table=None):
    """查找 INSERT INTO target_table (...) SELECT 的匹配项。"""
    matches = iter_insert_select_matches(source_sql)
    if not matches:
        return None

    if target_table:
        target_table = target_table.upper()
        for match in reversed(matches):
            if match.group(1).upper() == target_table:
                return match
    return matches[0]


def iter_source_sql_insert_blocks(source_sql, base_match=None):
    """把（可能由多个子节点拼接而成的）source_sql 切成互不重叠的 INSERT...SELECT 语句段。

    同一张表可能被多段 INSERT 分别写入且列集合不同（例如平台把子节点 SQL 依次拼接），
    这里返回与 base_match 目标表相同的所有语句段 (target_table, 起始位置, 语句片段)。
    """
    matches = iter_insert_select_matches(source_sql)
    if not matches:
        return []

    base_target = ''
    if base_match is not None:
        base_target = normalize_sql_identifier(base_match.group(1))
    else:
        base_target = normalize_sql_identifier(matches[0].group(1))

    blocks = []
    for index, match in enumerate(matches):
        if normalize_sql_identifier(match.group(1)) != base_target:
            continue
        end = matches[index + 1].start() if index + 1 < len(matches) else len(source_sql)
        blocks.append((match.group(1), match.start(), source_sql[match.start():end]))
    return blocks


def is_sql_quote_start(sql_text, index):
    """判断当前位置的引号是否像 SQL 字符串/标识符起点。"""
    if not sql_text or index >= len(sql_text):
        return False

    quote = sql_text[index]
    if quote == '"':
        return True
    if quote != "'":
        return False

    if index == 0:
        return True

    previous = sql_text[index - 1]
    if previous.isspace() or previous in "([{,=<>!+-*/%|&?:;~^":
        return True

    if previous.upper() in {'B', 'E', 'N', 'X'}:
        prefix_before = sql_text[index - 2] if index >= 2 else ''
        if not (prefix_before.isalnum() or prefix_before == '_'):
            return True

    return False


def is_recoverable_statement_semicolon(sql_text, semicolon_index):
    """识别异常 quote/括号状态下仍可证明的语句结束分号。"""
    next_index = skip_sql_gap(sql_text, semicolon_index + 1)
    if next_index >= len(sql_text):
        return True

    line_start = sql_text.rfind('\n', 0, next_index) + 1
    if sql_text[line_start:next_index].strip():
        return False
    return bool(re.match(
        r'\b(?:DELETE|INSERT|UPDATE|CREATE|DROP|TRUNCATE|MERGE)\b',
        sql_text[next_index:],
        re.IGNORECASE,
    ))


def enclosing_sql_function_name(sql_text, index):
    """返回 index 所在最内层未闭合括号对应的 SQL 函数名。"""
    stack = []
    quote = None
    i = 0
    while i < min(index, len(sql_text or '')):
        char = sql_text[i]
        if quote:
            if char == quote:
                if i + 1 < index and sql_text[i + 1] == quote:
                    i += 1
                else:
                    quote = None
        elif char in ("'", '"') and is_sql_quote_start(sql_text, i):
            quote = char
        elif sql_text.startswith('--', i):
            line_end = sql_text.find('\n', i + 2, index)
            if line_end == -1:
                break
            i = line_end
        elif sql_text.startswith('/*', i):
            comment_end = sql_text.find('*/', i + 2, index)
            if comment_end == -1:
                break
            i = comment_end + 1
        elif char == '(':
            stack.append(i)
        elif char == ')' and stack:
            stack.pop()
        i += 1

    if not stack:
        return ''
    match = re.search(r'\b([A-Z_][A-Z0-9_]*)\s*$', sql_text[:stack[-1]], re.IGNORECASE)
    return match.group(1).upper() if match else ''


def is_recoverable_select_from_boundary(select_sql, index):
    """识别异常 quote/括号状态下行首 FROM 形成的 SELECT 字段边界。"""
    if not re.match(r'\bFROM\b', select_sql[index:], re.IGNORECASE):
        return False
    if enclosing_sql_function_name(select_sql, index) in {
        'EXTRACT',
        'OVERLAY',
        'SUBSTRING',
        'TRIM',
    }:
        return False
    line_start = select_sql.rfind('\n', 0, index) + 1
    if select_sql[line_start:index].strip():
        return False
    after_from = select_sql[index + len('FROM'):]
    return bool(re.match(
        r'\s+(?:\(|@?[`"]?[A-Z_][A-Z0-9_]*[`"]?(?:\s*\.\s*[`"]?[A-Z_][A-Z0-9_]*[`"]?)?)',
        after_from,
        re.IGNORECASE,
    ))


def is_recoverable_select_item_comma(sql_text, comma_index, item_start):
    """识别异常 quote/括号状态下仍可按 SELECT 输出别名切开的逗号。"""
    item = sql_text[item_start:comma_index].strip()
    if not re.search(r'\bAS\s+[`"]?[A-Z_][A-Z0-9_]*[`"]?\s*$', item, re.IGNORECASE):
        return False

    next_index = comma_index + 1
    while next_index < len(sql_text) and sql_text[next_index].isspace():
        next_index += 1
    if '\n' not in sql_text[comma_index:next_index]:
        return False
    return bool(re.match(
        r'(?:CASE\b|CAST\s*\(|COALESCE\s*\(|NULLIF\s*\(|'
        r'[`"]?[A-Z_][A-Z0-9_]*[`"]?(?:\s*\.|\b)|\*)',
        sql_text[next_index:],
        re.IGNORECASE,
    ))


def extract_sql_statement_from(source_sql, start):
    """从 start 开始截取一条 SQL 语句，按顶层分号结束。"""
    if not source_sql:
        return ''

    depth = 0
    quote = None
    i = start
    while i < len(source_sql):
        char = source_sql[i]
        if char == ';' and is_recoverable_statement_semicolon(source_sql, i):
            return source_sql[start:i + 1].strip()
        if quote:
            if char == quote:
                if i + 1 < len(source_sql) and source_sql[i + 1] == quote:
                    i += 1
                else:
                    quote = None
        elif char in ("'", '"') and is_sql_quote_start(source_sql, i):
            quote = char
        elif source_sql.startswith('--', i):
            line_end = source_sql.find('\n', i + 2)
            if line_end == -1:
                break
            i = line_end
            continue
        elif source_sql.startswith('/*', i):
            comment_end = source_sql.find('*/', i + 2)
            if comment_end == -1:
                break
            i = comment_end + 2
            continue
        elif char == '(':
            depth += 1
        elif char == ')' and depth > 0:
            depth -= 1
        elif depth == 0:
            if char == ';':
                return source_sql[start:i + 1].strip()
            if is_next_top_level_sql_statement_start(source_sql, i, start):
                return source_sql[start:i].strip()
        i += 1
    return source_sql[start:].strip()


def is_next_top_level_sql_statement_start(sql_text, index, statement_start):
    """识别缺少分号时下一条顶层 SQL 的开始位置。"""
    if index <= statement_start:
        return False
    if not re.match(r'\b(?:DELETE|INSERT|UPDATE|CREATE|DROP|TRUNCATE|MERGE)\b', sql_text[index:], re.IGNORECASE):
        return False

    line_start = sql_text.rfind('\n', 0, index) + 1
    if sql_text[line_start:index].strip():
        return False

    previous = sql_text[:index].rstrip()
    if not previous:
        return False
    return previous[-1] not in {',', '(', '='}


def extract_select_from_insert_match(source_sql, match):
    """从 INSERT SELECT 匹配项中截取当前语句的 SELECT 部分。"""
    if not source_sql or not match:
        return ''
    select_start = match.end() - len("SELECT")
    return extract_sql_statement_from(source_sql, select_start)


def extract_select_from_insert_target(source_sql, target_table=None):
    """从指定 INSERT 目标表对应的 SELECT 开始提取 SQL。"""
    match = find_insert_select_match(source_sql, target_table)
    if not match:
        return extract_select_from_source_sql(source_sql)
    return extract_select_from_insert_match(source_sql, match)


def extract_measure_field_from_select(select_sql):
    """从SELECT语句中提取度量字段（通常是SUM聚合的字段）
    返回格式：字段名（如 REGISTER_PERSON_QTY）
    """
    if not select_sql:
        return 'MOLECULE_VALUE'
    
    import re
    
    # 查找 SUM(...) 表达式
    # 模式匹配 SUM( 后面任意字符直到 )，但避免嵌套括号问题（简单处理）
    sum_pattern = r'SUM\s*\(\s*([^)]+)\s*\)'
    matches = re.findall(sum_pattern, select_sql, re.IGNORECASE)
    
    if matches:
        # 取第一个 SUM 表达式
        sum_expr = matches[0]
        
        # 检查是否为 CASE WHEN 表达式
        if 'CASE' in sum_expr.upper() and 'THEN' in sum_expr.upper():
            # 处理 CASE WHEN ... THEN field ... END
            # 查找 THEN 之后的字段
            then_pattern = r'THEN\s+([A-Z_][A-Z0-9_.]*\b|[A-Z_][A-Z0-9_]*\.[A-Z_][A-Z0-9_]*)'
            then_matches = re.findall(then_pattern, sum_expr, re.IGNORECASE)
            if then_matches:
                # 取第一个 THEN 之后的字段
                field_expr = then_matches[0]
                # 移除表别名
                if '.' in field_expr:
                    field = field_expr.split('.')[-1]
                else:
                    field = field_expr
                # 清理字段名
                field = extract_clean_field_name(field)
                if field and field != '0' and field != '1':
                    return field
        
        # 不是 CASE WHEN，直接提取字段
        # 提取字段名：可能是 DWS_TABLE.FIELD 或 FIELD
        # 移除表别名和空格
        field = sum_expr.strip()
        # 分割点号
        if '.' in field:
            field = field.split('.')[-1]
        
        # 清理字段名（移除 AS 别名等）
        field = extract_clean_field_name(field)
        if field and field != '0' and field != '1':
            return field
    
    # 如果没有找到SUM，尝试查找包含 QTY, AMOUNT, VALUE 的字段
    field_pattern = r'\b([A-Z_][A-Z0-9_]*(?:QTY|AMOUNT|VALUE|FEE)[A-Z0-9_]*)\b'
    field_matches = re.findall(field_pattern, select_sql, re.IGNORECASE)
    if field_matches:
        return field_matches[0]
    
    return 'MOLECULE_VALUE'


def extract_measure_expression_from_select(select_sql, measure_field_name=None):
    """从SELECT语句中提取度量字段的完整SUM表达式（包括CASE WHEN）
    返回格式：完整表达式（如 CASE WHEN ... THEN 1 ELSE 0 END）或字段名
    
    参数：
    - select_sql: SELECT语句
    - measure_field_name: 目标字段名（如 FLU_POSITIVE_PATHOLOGY_BEFORE_DRUG_QTY），用于精确匹配
    """
    if not select_sql:
        return 'MOLECULE_VALUE'
    
    import re
    
    # 如果指定了目标字段名，尝试精确匹配该字段的SUM表达式
    if measure_field_name:
        # 方法1：先找到字段名的位置，然后向前查找SUM表达式
        # 查找字段名的位置
        field_pattern = re.escape(measure_field_name)
        field_match = re.search(field_pattern, select_sql, re.IGNORECASE)
        
        if field_match:
            field_end_pos = field_match.end()
            # 从字段名位置向前查找最近的 SUM(CASE WHEN ... END)
            # 截取字段名之前的内容
            text_before = select_sql[:field_end_pos]
            
            # 从后向前查找 SUM(CASE WHEN
            # 找到最后一个 SUM( 的位置
            sum_positions = []
            for m in re.finditer(r'SUM\s*\(', text_before, re.IGNORECASE):
                sum_positions.append(m.start())
            
            if sum_positions:
                # 取最后一个 SUM( 的位置
                last_sum_pos = sum_positions[-1]
                # 提取从 SUM( 到字段名的内容
                sum_expr_text = text_before[last_sum_pos:]
                
                # 从 SUM( 后面提取表达式
                # 找到匹配的括号
                paren_count = 0
                expr_start = None
                for i, c in enumerate(sum_expr_text):
                    if c == '(':
                        if paren_count == 0:
                            expr_start = i + 1
                        paren_count += 1
                    elif c == ')':
                        paren_count -= 1
                        if paren_count == 0:
                            # 找到匹配的右括号
                            expr = sum_expr_text[expr_start:i].strip()
                            # 检查是否是CASE WHEN
                            if expr.upper().startswith('CASE'):
                                return expr
                            break
        
        # 方法2：使用正则表达式匹配 SUM(...) field_name 格式
        # 匹配 SUM( 后面任意字符直到 ) field_name
        pattern = r'SUM\s*\(([^)]+)\)\s*' + re.escape(measure_field_name)
        match = re.search(pattern, select_sql, re.IGNORECASE)
        if match:
            expr = match.group(1).strip()
            if expr.upper().startswith('CASE'):
                return expr
            return expr
        
        # 方法3：匹配包含CASE WHEN的表达式
        # 使用更精确的模式：匹配 SUM(CASE WHEN ... END) 后面跟着字段名
        pattern = r'SUM\s*\(\s*(CASE\s+WHEN\s+.*?\s+END)\s*\)\s*' + re.escape(measure_field_name)
        match = re.search(pattern, select_sql, re.IGNORECASE | re.DOTALL)
        if match:
            return match.group(1).strip()
    
    # 如果没有指定字段名，返回第一个SUM表达式
    # 匹配 SUM(CASE WHEN ... END) 格式
    case_pattern = r'SUM\s*\(\s*(CASE\s+WHEN.*?END)\s*\)'
    case_matches = re.findall(case_pattern, select_sql, re.IGNORECASE | re.DOTALL)
    if case_matches:
        return case_matches[0].strip()
    
    # 匹配简单 SUM(field) 格式
    sum_pattern = r'SUM\s*\(\s*([A-Z_][A-Z0-9_.]*\.[A-Z_][A-Z0-9_]*|[A-Z_][A-Z0-9_]*)\s*\)'
    sum_matches = re.findall(sum_pattern, select_sql, re.IGNORECASE)
    if sum_matches:
        return sum_matches[0].strip()
    
    return 'MOLECULE_VALUE'


def extract_source_table_from_select(select_sql):
    """从SELECT语句中提取源表名（FROM子句后的第一个表）
    返回格式：表名（如 DWS_OUTP_REGISTER_MAIN_D）
    """
    if not select_sql:
        return ''

    select_sql = strip_sql_line_comments(select_sql)

    # 查找 FROM 关键字后的表名，支持 ODR60.DWS_TABLE / @HDW_SCHEMA.TABLE 这类模式前缀。
    span = find_select_clause_span(select_sql)
    from_scope = select_sql[span[1]:] if span else select_sql
    from_scope = mask_parenthesized_sql(from_scope)
    from_pattern = r'\bFROM\s+(?:@?[A-Z_][A-Z0-9_]*\s*\.\s*)?([`"]?)([A-Z_][A-Z0-9_]*)\1\b'
    match = re.search(from_pattern, from_scope, re.IGNORECASE)
    if match:
        return match.group(2).upper()
    
    # 如果没找到，尝试查找包含 DWS_ 或 HDW_ 的表名
    table_pattern = r'\b([A-Z_][A-Z0-9_]*(?:DWS|HDW)[A-Z0-9_]*)\b'
    table_matches = re.findall(table_pattern, from_scope, re.IGNORECASE)
    if table_matches:
        return table_matches[0].upper()
    
    return ''


def resolve_dws_source_select(select_sql):
    """定位真正读取 DWS_* 基表的 SELECT。

    ADS 的 source_sql 常见写法是:
        INSERT INTO ADS ...
        SELECT QTY_SRC.*, CASE ...
        FROM (SELECT ... FROM ODR60.DWS_XXX ...) QTY_SRC
    顶层 FROM 是派生表，`extract_source_table_from_select` 会返回空。
    这里递归下钻派生表，返回内层直接读取 DWS_* 基表的 SELECT 和表名。
    """
    if not select_sql:
        return '', ''
    direct_table = extract_source_table_from_select(select_sql)
    if direct_table and direct_table.upper().startswith('DWS_'):
        return select_sql, direct_table
    for start, end in find_sql_parenthesis_pairs(select_sql):
        inner = select_sql[start + 1:end].strip()
        if not re.match(r'(?is)^\s*(?:SELECT|WITH)\b', inner):
            continue
        inner_select, inner_table = resolve_dws_source_select(inner)
        if inner_select:
            return inner_select, inner_table
    return '', ''


def map_dws_measure_fields(ads_table, expression):
    """按显式规则把 ADS 的度量字段替换成 DWS 基表字段表达式。"""
    rules = DWS_MEASURE_FIELD_PROJECTION_RULES.get(str(ads_table or '').upper(), {})
    if not rules or not expression:
        return expression, False
    result = expression
    applied = False
    for field, replacement in rules.items():
        pattern = re.compile(
            rf'(?i)\b(?:[A-Z_][A-Z0-9_]*\.)?{re.escape(field)}\b'
        )
        if pattern.search(result):
            result = pattern.sub(replacement, result)
            applied = True
    return result, applied


def extract_source_table_alias_from_select(select_sql, table_name):
    """从 SELECT 语句中提取源表别名。"""
    if not select_sql or not table_name:
        return ''

    select_sql = strip_sql_line_comments(select_sql)
    from_pattern = (
        r'\bFROM\s+(?:@?\w+\.)?' + re.escape(table_name) +
        r'\b(?:\s+(?:AS\s+)?([A-Z_][A-Z0-9_]*))?'
    )
    match = re.search(from_pattern, select_sql, re.IGNORECASE)
    if not match:
        return ''

    alias = match.group(1) or ''
    if alias.upper() in {'WHERE', 'JOIN', 'LEFT', 'RIGHT', 'INNER', 'FULL', 'GROUP', 'ORDER'}:
        return ''
    return alias


def parse_whole_function_call(expression):
    """解析完整函数调用表达式，返回 (函数名, 参数文本)。"""
    text = strip_balanced_outer_parentheses((expression or '').strip())
    match = re.match(r'^([A-Z_][A-Z0-9_]*)\s*\(', text, re.IGNORECASE)
    if not match:
        return '', ''
    open_index = text.find('(', match.start())
    close_index = find_matching_parenthesis(text, open_index)
    if close_index == -1 or text[close_index + 1:].strip():
        return '', ''
    return match.group(1).upper(), text[open_index + 1:close_index].strip()


def parse_simple_field_reference(expression):
    """解析简单字段引用，返回 (qualifier, field)。qualifier 允许为空。"""
    text = strip_balanced_outer_parentheses((expression or '').strip())
    match = re.match(
        r'^(?:(?P<qualifier>[A-Z_][A-Z0-9_]*)\.)?(?P<field>[A-Z_][A-Z0-9_]*)$',
        text,
        re.IGNORECASE,
    )
    if not match:
        return None
    return (match.group('qualifier') or '').upper(), match.group('field').upper()


def parse_cast_source_expression(expression):
    """解析 CAST(source AS type) 的 source 表达式。"""
    text = strip_balanced_outer_parentheses((expression or '').strip())
    if not re.match(r'^CAST\s*\(', text, re.IGNORECASE):
        return ''

    open_index = text.find('(')
    close_index = find_matching_parenthesis(text, open_index)
    if close_index == -1 or text[close_index + 1:].strip():
        return ''

    cast_body = text[open_index + 1:close_index].strip()
    depth = 0
    quote = None
    for index in range(len(cast_body)):
        char = cast_body[index]
        if quote:
            if char == quote:
                if index + 1 < len(cast_body) and cast_body[index + 1] == quote:
                    continue
                quote = None
        elif char in ("'", '"') and is_sql_quote_start(cast_body, index):
            quote = char
        elif char == '(':
            depth += 1
        elif char == ')' and depth > 0:
            depth -= 1
        elif depth == 0 and re.match(r'\s+AS\s+', cast_body[index:], re.IGNORECASE):
            return cast_body[:index].strip()
    return ''


def extract_single_field_reference_from_ignorable_wnbi(expression, preferred_alias=None):
    """从可忽略 WNBI 包装函数中提取唯一可证明字段引用。"""
    field_ref = parse_simple_field_reference(expression)
    preferred_alias = (preferred_alias or '').upper()
    if field_ref:
        qualifier, field = field_ref
        if preferred_alias and qualifier and qualifier != preferred_alias:
            return None
        return field_ref

    cast_source = parse_cast_source_expression(expression)
    if cast_source:
        return extract_single_field_reference_from_ignorable_wnbi(
            cast_source,
            preferred_alias,
        )

    function_name, args_text = parse_whole_function_call(expression)
    if function_name in WNBI_CURRENT_TIME_FUNCTIONS:
        return None
    if function_name in UNIQUE_FIELD_FALLBACK_FUNCTIONS:
        field_refs = []
        for arg in split_sql_csv(args_text):
            nested_ref = extract_single_field_reference_from_ignorable_wnbi(arg, preferred_alias)
            if nested_ref and nested_ref not in field_refs:
                field_refs.append(nested_ref)
        if len(field_refs) == 1:
            return field_refs[0]
        return None
    if function_name not in IGNORABLE_WNBI_WRAPPER_FUNCTIONS:
        return None

    field_refs = []
    for arg in split_sql_csv(args_text):
        nested_ref = extract_single_field_reference_from_ignorable_wnbi(arg, preferred_alias)
        if nested_ref and nested_ref not in field_refs:
            field_refs.append(nested_ref)
    if len(field_refs) == 1:
        return field_refs[0]
    return None


def unwrap_ignorable_wnbi_wrapper_expression(expression):
    """把完整包裹单一字段的 WNBI 函数解成真实字段引用。"""
    field_ref = extract_single_field_reference_from_ignorable_wnbi(expression)
    if not field_ref:
        return expression
    qualifier, field = field_ref
    return f"{qualifier}.{field}" if qualifier else field


def _extract_time_field_ref_from_expression(expression, source_alias, visible_qualifiers):
    """从单个 TIME_KEY 表达式中提取可证明字段引用。"""
    function_name, args_text = parse_whole_function_call(expression)
    if function_name == 'DATE':
        args = split_sql_csv(args_text)
        if len(args) != 1:
            return None
        return _extract_time_field_ref_from_expression(
            args[0],
            source_alias,
            visible_qualifiers,
        )

    field_ref = extract_single_field_reference_from_ignorable_wnbi(
        expression,
        preferred_alias=source_alias,
    )
    if field_ref:
        return field_ref

    field_ref = extract_single_field_reference_from_ignorable_wnbi(expression)
    if field_ref:
        qualifier, _field = field_ref
        if not qualifier or qualifier.upper() in visible_qualifiers:
            return field_ref
    return None


def _normalize_snapshot_expression(expression):
    """规范化快照日期表达式，仅用于同一条 SELECT 内的严格等值比较。"""
    return re.sub(
        r'\s+',
        '',
        strip_balanced_outer_parentheses((expression or '').strip()),
    ).upper()


def _extract_snapshot_equivalent_time_field(select_sql, time_expression, visible_qualifiers):
    """从 `业务字段 = 运行时快照日期` 证明 TIME_KEY 对应的业务快照字段。"""
    if not expression_is_default_query_time(time_expression):
        return None
    normalized_time = _normalize_snapshot_expression(time_expression)
    if not normalized_time:
        return None
    for condition in extract_top_level_where_conditions_from_select(select_sql):
        operands = parse_simple_equality_operands(condition)
        if not operands:
            continue
        left, right = operands
        if _normalize_snapshot_expression(left) == normalized_time:
            candidate = right
        elif _normalize_snapshot_expression(right) == normalized_time:
            candidate = left
        else:
            continue
        field_ref = parse_simple_field_reference(candidate)
        if not field_ref:
            continue
        qualifier, _field = field_ref
        if qualifier and qualifier.upper() in visible_qualifiers:
            return field_ref
    return None


def is_runtime_snapshot_time_equality(condition, qualifier, field):
    """识别 `快照字段 = NOW 派生运行时日期` 装载条件。"""
    operands = parse_simple_equality_operands(condition)
    if not operands:
        return False
    expected = ((qualifier or '').upper(), (field or '').upper())
    for field_side, runtime_side in (operands, tuple(reversed(operands))):
        field_ref = parse_simple_field_reference(field_side)
        if field_ref == expected and expression_is_default_query_time(runtime_side):
            return True
    return False


def extract_time_field_ref_from_ads_select(select_sql, source_alias, target_columns=None):
    """从 ADS source_sql 的 TIME_KEY 表达式中提取可证明的来源字段引用。"""
    if not select_sql or not source_alias:
        return None

    select_clause = extract_select_clause(strip_sql_line_comments(select_sql))
    alias_to_table, _table_to_alias = extract_table_alias_map(select_sql)
    visible_qualifiers = set(alias_to_table.keys()) | set(alias_to_table.values())
    _modifier, select_items_sql = split_select_modifier_prefix(select_clause)
    select_items = split_sql_csv(select_items_sql)
    for item in select_items:
        expression, alias = split_expression_alias(item)
        if alias.upper() != 'TIME_KEY':
            continue
        field_ref = _extract_time_field_ref_from_expression(
            expression,
            source_alias,
            visible_qualifiers,
        )
        if not field_ref:
            field_ref = _extract_snapshot_equivalent_time_field(
                select_sql,
                expression,
                visible_qualifiers,
            )
        if field_ref:
            return field_ref

    for index, target_column in enumerate(target_columns or []):
        if normalize_sql_identifier(target_column) != 'TIME_KEY' or index >= len(select_items):
            continue
        expression, _alias = split_expression_alias(select_items[index])
        field_ref = _extract_time_field_ref_from_expression(
            expression,
            source_alias,
            visible_qualifiers,
        )
        if not field_ref:
            field_ref = _extract_snapshot_equivalent_time_field(
                select_sql,
                expression,
                visible_qualifiers,
            )
        if field_ref:
            return field_ref
    return None


def extract_time_field_from_ads_select(select_sql, source_alias):
    """从 ADS source_sql 的 TIME_KEY 表达式中提取主 DWS 时间字段。"""
    field_ref = extract_time_field_ref_from_ads_select(select_sql, source_alias)
    if not field_ref:
        return ''
    qualifier, field = field_ref
    if qualifier and qualifier != (source_alias or '').upper():
        return ''
    return field


def normalize_table_alias(expression, source_alias, target_alias):
    """把表达式里的源表别名统一成目标别名。"""
    if not expression:
        return expression
    if source_alias and source_alias != target_alias:
        expression = re.sub(
            rf'\b{re.escape(source_alias)}\.',
            f'{target_alias}.',
            expression,
            flags=re.IGNORECASE,
        )
    return expression


def split_sql_csv(sql_text):
    """按顶层逗号拆分 SQL 片段，忽略括号和字符串中的逗号。"""
    if not sql_text:
        return []

    items = []
    start = 0
    depth = 0
    quote = None
    i = 0
    while i < len(sql_text):
        char = sql_text[i]
        if quote:
            if char == quote:
                if i + 1 < len(sql_text) and sql_text[i + 1] == quote:
                    i += 1
                else:
                    quote = None
        elif char in ("'", '"') and is_sql_quote_start(sql_text, i):
            quote = char
        elif char == '(':
            depth += 1
        elif char == ')' and depth > 0:
            depth -= 1
        elif char == ',' and (depth == 0 or is_recoverable_select_item_comma(sql_text, i, start)):
            items.append(sql_text[start:i].strip())
            start = i + 1
        i += 1

    tail = sql_text[start:].strip()
    if tail:
        items.append(tail)
    return items


def extract_select_clause(select_sql):
    """提取 SELECT 和 FROM 之间的字段列表。"""
    if not select_sql:
        return ''

    select_span = find_top_level_select_span(select_sql)
    if not select_span:
        return ''

    start = select_span[1]
    depth = 0
    quote = None
    i = start
    while i < len(select_sql):
        char = select_sql[i]
        if quote:
            if char == quote:
                if i + 1 < len(select_sql) and select_sql[i + 1] == quote:
                    i += 1
                else:
                    quote = None
        elif char in ("'", '"') and is_sql_quote_start(select_sql, i):
            quote = char
        elif char == '(':
            depth += 1
        elif char == ')' and depth > 0:
            depth -= 1
        elif (depth == 0 or is_recoverable_select_from_boundary(select_sql, i)) and SQL_FROM_KEYWORD_RE.match(select_sql, i):
            return select_sql[start:i].strip()
        i += 1
    return select_sql[start:].strip()


def find_top_level_select_span(sql_text):
    """返回顶层 SELECT 关键字在原 SQL 中的 (start, end)。"""
    if not sql_text:
        return None

    depth = 0
    quote = None
    i = 0
    while i < len(sql_text):
        char = sql_text[i]
        if quote:
            if char == quote:
                if i + 1 < len(sql_text) and sql_text[i + 1] == quote:
                    i += 1
                else:
                    quote = None
        elif char in ("'", '"') and is_sql_quote_start(sql_text, i):
            quote = char
        elif char == '(':
            depth += 1
        elif char == ')' and depth > 0:
            depth -= 1
        elif depth == 0 and SQL_SELECT_KEYWORD_RE.match(sql_text, i):
            return i, i + len("SELECT")
        i += 1
    if re.match(r'^\s*WITH\b', sql_text or '', re.IGNORECASE):
        _cte_selects, final_select = extract_top_level_cte_selects(sql_text)
        if final_select:
            final_start = sql_text.rfind(final_select)
            if final_start != -1:
                return final_start, final_start + len("SELECT")
    return None


def find_select_clause_span(select_sql):
    """返回 SELECT 字段列表在 SQL 字符串中的 (start, end)。"""
    if not select_sql:
        return None

    select_span = find_top_level_select_span(select_sql)
    if not select_span:
        return None

    start = select_span[1]
    depth = 0
    quote = None
    i = start
    while i < len(select_sql):
        char = select_sql[i]
        if quote:
            if char == quote:
                if i + 1 < len(select_sql) and select_sql[i + 1] == quote:
                    i += 1
                else:
                    quote = None
        elif char in ("'", '"') and is_sql_quote_start(select_sql, i):
            quote = char
        elif char == '(':
            depth += 1
        elif char == ')' and depth > 0:
            depth -= 1
        elif (depth == 0 or is_recoverable_select_from_boundary(select_sql, i)) and SQL_FROM_KEYWORD_RE.match(select_sql, i):
            return start, i
        i += 1
    return start, len(select_sql)


def is_calculation_type_zero(caliber_info):
    """判断指标计算类型是否为 0。"""
    value = caliber_info.get('calculation_type')
    if value is None:
        value = caliber_info.get('计算类型')
    try:
        return int(value) == 0
    except (TypeError, ValueError):
        return False


ADS_METRIC_ALIASES = {
    'MOLECULE_VALUE',
    'DENOMINATOR_VALUE',
    'BI_VALUE',
    'FZ',
    'FM',
}


def wrap_molecule_value_with_count_distinct(sql_middle):
    """将 SELECT 列表中别名为 molecule_value 的表达式包成 COUNT(DISTINCT ...)。"""
    span = find_select_clause_span(sql_middle)
    if not span:
        return sql_middle

    start, end = span
    select_clause = sql_middle[start:end]
    rewritten_clause = select_clause
    changed = False
    for item in split_sql_csv(select_clause):
        expression, alias = split_expression_alias(item)
        if alias.upper() != 'MOLECULE_VALUE' or not expression:
            continue
        if re.match(r'^\s*COUNT\s*\(\s*DISTINCT\b', expression, re.IGNORECASE):
            continue
        rewritten_item = f"COUNT(DISTINCT {expression}) molecule_value"
        rewritten_clause = rewritten_clause.replace(item, rewritten_item, 1)
        changed = True

    if not changed:
        return sql_middle
    return f"{sql_middle[:start]}{rewritten_clause}{sql_middle[end:]}"


def append_group_by_clause(sql_text, group_by_expressions):
    """在没有 GROUP BY 的聚合 SQL 中追加分组字段。"""
    group_by = " GROUP BY " + ", ".join(group_by_expressions)
    insert_match = re.search(r'\b(HAVING|ORDER\s+BY|LIMIT|OFFSET)\b', sql_text, re.IGNORECASE)
    if insert_match:
        return f"{sql_text[:insert_match.start()].rstrip()}{group_by} {sql_text[insert_match.start():].lstrip()}"

    stripped = sql_text.rstrip()
    if stripped.endswith(';'):
        return f"{stripped[:-1].rstrip()}{group_by};"
    return f"{stripped}{group_by}"


def is_static_group_by_constant_expression(expression):
    """识别投影后只剩常量的分组项；常量分组不改变聚合粒度。"""
    text = strip_balanced_outer_parentheses((expression or '').strip())
    if not text:
        return False
    if text.upper() == 'NULL':
        return True
    _literal_value, is_literal = parse_simple_sql_literal(text)
    if is_literal:
        return True
    cast_match = re.fullmatch(
        r'(?is)CAST\s*\(\s*(?P<inner>.+?)\s+AS\s+[A-Z_][A-Z0-9_]*(?:\s*\([^)]*\))?\s*\)',
        text,
    )
    if cast_match:
        return is_static_group_by_constant_expression(cast_match.group('inner'))
    return False


def keep_ads_metric_select_columns(sql_middle):
    """ADS 层 SELECT 列表仅保留指标值列。"""
    span = find_select_clause_span(sql_middle)
    if not span:
        return sql_middle

    start, end = span
    select_clause = sql_middle[start:end]
    kept_items = []
    inferred_metric_items = []
    for item in split_sql_csv(select_clause):
        expression, alias = split_expression_alias(item)
        output_name = alias
        if not output_name and re.fullmatch(r'(?i)(?:[A-Z_][A-Z0-9_]*\.)?[A-Z_][A-Z0-9_]*', expression.strip()):
            output_name = expression.strip().rsplit('.', 1)[-1]
        if output_name.upper() in ADS_METRIC_ALIASES:
            kept_items.append(item.strip())
        elif (
            output_name.upper() not in ADS_QUERY_SCOPE_GROUP_FIELDS
            and not output_name.upper().endswith('_KEY')
        ):
            inferred_metric_items.append((expression, output_name, item.strip()))

    if not kept_items:
        if len(inferred_metric_items) != 1:
            return sql_middle
        expression, _alias, _item = inferred_metric_items[0]
        if not expression:
            return sql_middle
        kept_items = [f"{expression.strip()} AS molecule_value"]

    rewritten_clause = " " + ", ".join(kept_items) + " "
    return f"{sql_middle[:start]}{rewritten_clause}{sql_middle[end:]}"


def is_ads_query_scope_group_item(group_item):
    """识别 ADS 层仅用于查询范围拆分的分组字段。"""
    expression = (group_item or '').strip().rstrip(';').strip()
    if not expression:
        return False
    expression = re.sub(r'[`"]', '', expression).upper()
    expression = strip_balanced_outer_parentheses(expression)
    expression = re.sub(r'\b[A-Z_][A-Z0-9_]*\.', '', expression)

    function_match = re.fullmatch(r'(?:WNBI_DATE|DATE)\s*\(\s*(.+?)\s*\)', expression, re.IGNORECASE)
    if function_match:
        expression = strip_balanced_outer_parentheses(function_match.group(1).strip())

    cast_match = re.fullmatch(
        r'CAST\s*\(\s*(.+?)\s+AS\s+DATE\s*\)',
        expression,
        re.IGNORECASE,
    )
    if cast_match:
        expression = strip_balanced_outer_parentheses(cast_match.group(1).strip())

    expression = re.sub(r'\b[A-Z_][A-Z0-9_]*\.', '', expression).upper()
    return expression in ADS_QUERY_SCOPE_GROUP_FIELDS


def strip_ads_query_scope_group_by(sql_middle):
    """删除 ADS 指标值 SQL 中只按查询维度拆分的 GROUP BY。"""
    if not sql_middle or not re.search(r'\bGROUP\s+BY\b', sql_middle, re.IGNORECASE):
        return sql_middle

    group_start = find_top_level_keyword(sql_middle, 0, (r'\bGROUP\s+BY\b',))
    if group_start < 0:
        return sql_middle

    group_match = re.match(r'\s*GROUP\s+BY\b', sql_middle[group_start:], re.IGNORECASE)
    if not group_match:
        return sql_middle
    group_body_start = group_start + group_match.end()
    group_end = find_top_level_keyword(
        sql_middle,
        group_body_start,
        (r'\bHAVING\b', r'\bORDER\s+BY\b', r'\bLIMIT\b', r'\bUNION\b', r';'),
    )
    if group_end < 0:
        group_end = len(sql_middle)

    group_items = split_sql_csv(sql_middle[group_body_start:group_end].strip())
    if not group_items or not all(is_ads_query_scope_group_item(item) for item in group_items):
        return sql_middle

    return f"{sql_middle[:group_start].rstrip()}{sql_middle[group_end:]}"


def extract_insert_target_columns(source_sql, target_table=None):
    """从 INSERT INTO table(col1, col2...) 中提取目标字段顺序。"""
    match = find_insert_select_match(source_sql, target_table)
    if not match:
        return []
    columns = match.group(2)
    if columns:
        return [column.strip().strip('"').upper() for column in split_sql_csv(columns) if column.strip()]

    target_name = normalize_sql_identifier(match.group(1))
    return extract_create_table_columns_by_table(source_sql, before_index=match.start()).get(target_name, [])


def split_expression_alias(select_item):
    """拆出 SELECT 字段表达式和别名。"""
    item = strip_sql_line_comments(select_item or '').strip()
    if not item:
        return '', ''

    as_match = re.search(r'\s+AS\s+([`"]?)([A-Z_][A-Z0-9_]*)\1\s*$', item, re.IGNORECASE)
    if as_match:
        return item[:as_match.start()].strip(), as_match.group(2).upper()

    depth = 0
    quote = None
    for i in range(len(item) - 1, -1, -1):
        char = item[i]
        if quote:
            if char == quote:
                quote = None
        elif char in ("'", '"') and is_sql_quote_start(item, i):
            quote = char
        elif char == ')':
            depth += 1
        elif char == '(' and depth > 0:
            depth -= 1
        elif char.isspace() and depth == 0:
            expression = item[:i].strip()
            alias = item[i:].strip().strip('"').strip('`')
            reserved_aliases = {
                'AND', 'AS', 'CASE', 'ELSE', 'END', 'FROM', 'GROUP', 'HAVING',
                'JOIN', 'ON', 'OR', 'ORDER', 'SELECT', 'THEN', 'WHEN', 'WHERE',
            }
            if (
                re.match(r'^[A-Z_][A-Z0-9_]*$', alias, re.IGNORECASE)
                and alias.upper() not in reserved_aliases
                and expression
            ):
                return expression, alias.upper()
            break
    return item, ''


def infer_simple_select_output_field(expression):
    """推断 CTAS 简单字段表达式的输出列名。"""
    expr = (expression or '').strip().strip('"')
    expr = re.sub(r'^\s*(?:DISTINCT|ALL)\s+', '', expr, flags=re.IGNORECASE).strip()
    parts = [part.strip().strip('"') for part in expr.split('.')]
    if len(parts) not in (1, 2):
        return ''
    if all(re.match(r'^[A-Z_][A-Z0-9_]*$', part, re.IGNORECASE) for part in parts):
        return parts[-1].upper()
    return ''


def normalize_sql_identifier(identifier):
    """规范化 SQL 标识符，兼容 quoted schema/table/column。"""
    return (identifier or '').strip().strip('"`').upper()


def known_view_source_sql(table_name):
    """返回生成器内置的受控视图 SQL。"""
    table_name = normalize_sql_identifier(str(table_name or '').split('.')[-1])
    return KNOWN_VIEW_SOURCE_SQL.get(table_name, '')


def strip_sql_line_comments(sql_text):
    """移除 SQL 行注释，保留字符串字面量中的 --。"""
    lines = []
    for line in (sql_text or '').splitlines():
        quote = None
        cut_at = None
        i = 0
        while i < len(line):
            char = line[i]
            if quote:
                if char == quote:
                    if i + 1 < len(line) and line[i + 1] == quote:
                        i += 1
                    else:
                        quote = None
            elif char in ("'", '"'):
                quote = char
            elif char == '-' and i + 1 < len(line) and line[i + 1] == '-':
                cut_at = i
                break
            i += 1
        cleaned = line[:cut_at].rstrip() if cut_at is not None else line
        if cleaned.strip():
            lines.append(cleaned)
    return '\n'.join(lines)


def strip_sql_block_comments(sql_text):
    """移除 SQL 块注释，保留字符串字面量中的 /* */。"""
    text = sql_text or ''
    result = []
    quote = None
    i = 0
    while i < len(text):
        char = text[i]
        if quote:
            result.append(char)
            if char == quote:
                if i + 1 < len(text) and text[i + 1] == quote:
                    result.append(text[i + 1])
                    i += 2
                    continue
                quote = None
            i += 1
            continue
        if char in ("'", '"'):
            quote = char
            result.append(char)
            i += 1
            continue
        if text.startswith('/*', i):
            comment_end = text.find('*/', i + 2)
            comment_text = text[i:] if comment_end == -1 else text[i:comment_end + 2]
            newline_count = comment_text.count('\n')
            result.append('\n' * newline_count if newline_count else ' ')
            i = len(text) if comment_end == -1 else comment_end + 2
            continue
        result.append(char)
        i += 1
    return ''.join(result)


def strip_sql_comments(sql_text):
    """移除 SQL 行注释和块注释，保留字符串字面量。"""
    return strip_sql_line_comments(strip_sql_block_comments(sql_text))


def extract_select_expression_map(source_sql, target_table=None):
    """从抽取 SQL 的 SELECT 列表生成 target_field -> source_expression 映射。

    source_sql 可能由多个子节点 SQL 拼接而成，同一张表会被多段 INSERT 分别写入且列集合不同。
    基准段仍按现行规则解析，再用同表的其它语句段补齐基准段缺失的字段，
    避免把「其它子节点已输出的字段」误判为未映射而拒绝生成。
    """
    source_sql = strip_sql_comments(source_sql)
    select_sql = extract_effective_select_from_source_sql(source_sql, target_table)
    insert_columns = extract_insert_target_columns(source_sql, target_table)
    result = extract_select_expression_map_from_select(select_sql, insert_columns)

    base_match = find_insert_select_match(source_sql, target_table)
    if base_match is None:
        return result

    for block_target, block_start, block_sql in iter_source_sql_insert_blocks(source_sql, base_match):
        if block_start == base_match.start():
            continue
        block_map = extract_select_expression_map_from_select(
            extract_effective_select_from_source_sql(block_sql, block_target),
            extract_insert_target_columns(block_sql, block_target),
        )
        for field, expression in block_map.items():
            result.setdefault(field, expression)
    return result


def extract_effective_select_from_source_sql(source_sql, target_table=None):
    """提取用于字段投影的 SELECT；WITH SQL 使用最终 SELECT。"""
    source_sql = strip_sql_line_comments(source_sql)
    if re.match(r'^\s*WITH\b', source_sql or '', re.IGNORECASE):
        _cte_selects, final_select = extract_top_level_cte_selects(source_sql)
        if final_select:
            return final_select
    return extract_select_from_insert_target(source_sql, target_table)


def single_top_level_source_alias(select_sql):
    """当 SELECT 顶层只有一个 FROM/JOIN 来源时返回可引用别名。"""
    _alias_to_table, table_to_alias = extract_top_level_table_alias_map(select_sql)
    if len(table_to_alias) != 1:
        return ''
    table, alias = next(iter(table_to_alias.items()))
    return (alias or table or '').upper()


def first_top_level_source_alias(select_sql):
    """返回顶层 FROM 的第一个来源别名，用于主来源派生表字段过滤。"""
    if not select_sql:
        return ''
    select_sql = extract_select_from_source_sql(select_sql)
    span = find_select_clause_span(select_sql)
    if not span:
        return ''
    from_start = find_top_level_keyword(select_sql, span[1], (r'\bFROM\b',))
    if from_start == -1:
        return ''
    rest_start = skip_sql_gap(select_sql, from_start + len('FROM'))
    if rest_start >= len(select_sql):
        return ''
    if select_sql[rest_start] == '(':
        rest_end = find_matching_parenthesis(select_sql, rest_start)
        if rest_end == -1:
            return ''
        alias_match = re.match(
            r'\s*(?:AS\s+)?([A-Z_][A-Z0-9_]*)\b',
            select_sql[rest_end + 1:],
            re.IGNORECASE,
        )
        return alias_match.group(1).upper() if alias_match else ''

    table_ref = r'(?:@?[A-Z_][A-Z0-9_]*\.)?([A-Z_][A-Z0-9_]*)'
    alias_match = re.match(
        rf'{table_ref}(?:\s+(?:AS\s+)?'
        r'(?!(?:ON|WHERE|JOIN|LEFT|RIGHT|INNER|FULL|GROUP|ORDER)\b)'
        r'([A-Z_][A-Z0-9_]*))?',
        select_sql[rest_start:],
        re.IGNORECASE,
    )
    if not alias_match:
        return ''
    table = alias_match.group(1).upper()
    alias = (alias_match.group(2) or table).upper()
    return alias


def qualify_single_source_unqualified_projection_fields(expression_map, select_sql):
    """把单来源 SELECT 中的裸字段投影补成 alias.field，便于继续穿透临时表。"""
    source_alias = single_top_level_source_alias(select_sql)
    if not source_alias:
        return dict(expression_map or {})

    qualified = {}
    reserved = {
        'ALL', 'AND', 'AS', 'CASE', 'DISTINCT', 'ELSE', 'END', 'FALSE', 'FROM',
        'GROUP', 'HAVING', 'JOIN', 'NULL', 'ON', 'OR', 'ORDER', 'SELECT',
        'THEN', 'TRUE', 'WHEN', 'WHERE',
    }
    for field, expression in (expression_map or {}).items():
        expr = (expression or '').strip()
        if (
            re.fullmatch(r'[`"]?[A-Z_][A-Z0-9_]*[`"]?', expr, re.IGNORECASE)
            and expr.strip('`"').upper() not in reserved
        ):
            source_field = expr.strip('`"')
            expr = f"{source_alias}.{source_field}"
        qualified[field] = expr
    return qualified


def split_select_modifier_prefix(select_clause):
    """拆出 SELECT 列表前的 DISTINCT / DISTINCT ON 修饰符。"""
    clause = (select_clause or '').strip()
    if not clause:
        return '', ''

    distinct_on_match = re.match(r'(?is)^DISTINCT\s+ON\s*\(', clause)
    if distinct_on_match:
        open_index = clause.find('(', distinct_on_match.start())
        close_index = find_matching_parenthesis(clause, open_index)
        if close_index != -1:
            return clause[:close_index + 1].strip(), clause[close_index + 1:].strip()

    distinct_match = re.match(r'(?is)^DISTINCT\b', clause)
    if distinct_match:
        return clause[:distinct_match.end()].strip(), clause[distinct_match.end():].strip()

    all_match = re.match(r'(?is)^ALL\b', clause)
    if all_match:
        return clause[:all_match.end()].strip(), clause[all_match.end():].strip()

    return '', clause


def extract_select_modifier_prefix(select_sql):
    """提取 SELECT 修饰符，便于重渲染字段列表时保留 DISTINCT 语义。"""
    modifier, _select_items = split_select_modifier_prefix(extract_select_clause(select_sql))
    return modifier


def extract_select_expression_map_from_select(select_sql, target_columns=None):
    """从单条 SELECT 生成 target_field -> source_expression 映射，保留原表别名。"""
    select_clause = extract_select_clause(select_sql)
    if not select_clause:
        return {}

    _modifier, select_items_sql = split_select_modifier_prefix(select_clause)
    target_columns = [column.upper() for column in (target_columns or [])]
    result = {}
    for index, item in enumerate(split_sql_csv(select_items_sql)):
        expression, alias = split_expression_alias(item)
        target_field = alias or (target_columns[index] if index < len(target_columns) else '')
        if not target_field:
            target_field = infer_simple_select_output_field(expression)
        if target_field:
            result[target_field.upper()] = expression.strip()
    return result


def select_clause_tail(select_sql):
    """返回 SELECT 字段列表后的 FROM/JOIN/WHERE 片段。"""
    span = find_select_clause_span(select_sql)
    if not span:
        return ''
    return (select_sql or '')[span[1]:].strip().rstrip(';')


def add_qualified_refs_to_required_tables(sql_text, alias_to_table, required_by_table):
    """把 expression/tail 中的别名字段引用按真实表名累积为依赖字段。"""
    if not sql_text:
        return
    alias_to_table = alias_to_table or {}
    for qualifier, field in re.findall(
        r'\b([A-Z_][A-Z0-9_]*)\.([A-Z_][A-Z0-9_]*)\b',
        sql_text,
        re.IGNORECASE,
    ):
        table = alias_to_table.get(qualifier.upper(), qualifier.upper())
        if table:
            required_by_table[table.upper()].append(field.upper())


def ordered_projection_fields(expression_map, required_fields):
    """按原 SELECT 顺序返回 required_fields 中可投影字段。"""
    required_set = {field.upper() for field in (required_fields or []) if field}
    if not required_set:
        return list(expression_map.keys())
    return [field for field in expression_map.keys() if field in required_set]


def missing_projection_fields(expression_map, required_fields):
    """返回 required_fields 中无法由当前 SELECT 输出的字段。"""
    available = set(expression_map.keys())
    return [
        field
        for field in ordered_unique_upper(required_fields or [])
        if field and field.upper() not in available
    ]


def render_select_with_required_fields(select_sql, expression_map, required_fields):
    """按 required_fields 重渲染 SELECT 字段列表，保留原 FROM/JOIN/WHERE。"""
    fields = ordered_projection_fields(expression_map, required_fields)
    if not fields:
        return ''

    modifier = extract_select_modifier_prefix(select_sql)
    select_keyword = f"SELECT {modifier}" if modifier else "SELECT"
    select_items = [
        f"    {expression_map[field]} AS {field}"
        for field in fields
        if expression_map.get(field)
    ]
    if not select_items:
        return ''

    tail = select_clause_tail(select_sql)
    if not tail:
        return ''
    return select_keyword + "\n" + ",\n".join(select_items) + "\n" + tail


def extract_insert_projection_maps(source_sql):
    """提取所有 INSERT SELECT 的 target_table -> target_field/source_expression 映射。"""
    # 块注释里可能含逗号/括号（旧 DF 脚本常见整段注释掉的列），
    # 只删行注释会让 split_sql_csv 把注释内逗号当成列分隔，进而整列错位。
    source_sql = strip_sql_comments(source_sql)
    projection_maps = []
    create_table_columns_by_table = extract_create_table_columns_by_table(source_sql)
    for match in iter_insert_select_matches(source_sql):
        target_table = match.group(1).upper()
        select_sql = extract_select_from_insert_match(source_sql, match)
        select_clause = extract_select_clause(select_sql)
        if not select_clause:
            continue
        _modifier, select_items_sql = split_select_modifier_prefix(select_clause)

        insert_columns = []
        columns = match.group(2)
        if columns:
            insert_columns = [
                column.strip().strip('"').upper()
                for column in split_sql_csv(columns)
                if column.strip()
            ]
        else:
            insert_columns = create_table_columns_by_table.get(target_table, [])

        _alias_to_table, table_to_alias = extract_table_alias_map(select_sql)
        expression_map = {}
        for index, item in enumerate(split_sql_csv(select_items_sql)):
            expression, alias = split_expression_alias(item)
            target_field = alias or (insert_columns[index] if index < len(insert_columns) else '')
            if target_field:
                expression_map[target_field.upper()] = normalize_expression_aliases(expression.strip(), table_to_alias)

        if expression_map:
            projection_maps.append({
                'target_table': target_table,
                'expression_map': expression_map,
                'select_sql': select_sql,
                '_projection_kind': 'insert',
                '_start_index': match.start(),
            })
    projection_maps.extend(extract_create_table_select_projection_maps(source_sql))
    projection_maps.extend(extract_create_table_as_select_projection_maps(source_sql))
    return sorted(projection_maps, key=lambda projection: projection.get('_start_index', 0))


def extract_create_table_columns(column_definitions):
    """从 CREATE TABLE 字段定义中提取字段顺序。"""
    columns = []
    reserved = {'CONSTRAINT', 'PRIMARY', 'UNIQUE', 'KEY', 'CHECK', 'FOREIGN'}
    for item in split_sql_csv(column_definitions):
        item = item.strip()
        if not item:
            continue
        column = item.split()[0].strip('"').upper()
        if column and column not in reserved:
            columns.append(column)
    return columns


def extract_create_table_columns_by_table(source_sql, before_index=None):
    """提取 CREATE TABLE target (...) 的字段顺序，供无列清单 INSERT SELECT 复用。"""
    if not source_sql:
        return {}

    pattern = (
        r'\bCREATE\s+(?:(?:UNLOGGED|TEMP(?:ORARY)?)\s+)*TABLE\s+'
        r'(?:IF\s+NOT\s+EXISTS\s+)?'
        r'(?:@?[`"]?[A-Z_][A-Z0-9_]*[`"]?\s*\.\s*)?'
        r'[`"]?([A-Z_][A-Z0-9_]*)[`"]?\s*\('
    )
    result = {}
    for match in re.finditer(pattern, source_sql, re.IGNORECASE | re.DOTALL):
        if before_index is not None and match.start() > before_index:
            continue
        open_index = match.end() - 1
        close_index = find_matching_parenthesis(source_sql, open_index)
        if close_index == -1:
            continue
        table_name = normalize_sql_identifier(match.group(1))
        columns = extract_create_table_columns(source_sql[open_index + 1:close_index])
        if table_name and columns:
            result[table_name] = columns
    return result


def find_matching_parenthesis(sql_text, open_index):
    """查找 open_index 处左括号对应的右括号位置。"""
    depth = 0
    quote = None
    i = open_index
    while i < len(sql_text):
        char = sql_text[i]
        if quote:
            if char == quote:
                if i + 1 < len(sql_text) and sql_text[i + 1] == quote:
                    i += 1
                else:
                    quote = None
        elif char in ("'", '"') and is_sql_quote_start(sql_text, i):
            quote = char
        elif char == '(':
            depth += 1
        elif char == ')':
            depth -= 1
            if depth == 0:
                return i
        i += 1
    return -1


def skip_sql_gap(sql_text, index):
    """跳过空白和 SQL 注释。"""
    i = index
    while i < len(sql_text):
        if sql_text[i].isspace():
            i += 1
            continue
        if sql_text.startswith('--', i):
            line_end = sql_text.find('\n', i + 2)
            if line_end == -1:
                return len(sql_text)
            i = line_end + 1
            continue
        if sql_text.startswith('/*', i):
            comment_end = sql_text.find('*/', i + 2)
            if comment_end == -1:
                return len(sql_text)
            i = comment_end + 2
            continue
        break
    return i


def skip_create_index_statements(sql_text, index):
    """跳过 CREATE TABLE 后紧随的索引语句，保留旧 DF 表输出 SELECT 识别。"""
    i = skip_sql_gap(sql_text, index)
    while SQL_CREATE_INDEX_RE.match(sql_text, i):
        statement_end = find_top_level_keyword(sql_text, i, (r';',))
        if statement_end == -1:
            return i
        i = skip_sql_gap(sql_text, statement_end + 1)
    return i


def extract_create_table_select_projection_maps(source_sql):
    """提取 CREATE TABLE temp (...) 后紧邻 SELECT 的临时表字段映射。"""
    if not source_sql:
        return []
    source_sql = strip_sql_block_comments(source_sql)

    pattern = (
        r'\bCREATE\s+(?:(?:UNLOGGED|TEMP(?:ORARY)?)\s+)*TABLE\s+'
        r'(?:IF\s+NOT\s+EXISTS\s+)?'
        r'(?:@?[`"]?[A-Z_][A-Z0-9_]*[`"]?\s*\.\s*)?'
        r'[`"]?([A-Z_][A-Z0-9_]*)[`"]?\s*\('
    )
    projection_maps = []
    for match in re.finditer(pattern, source_sql, re.IGNORECASE | re.DOTALL):
        target_table = normalize_sql_identifier(match.group(1))
        open_index = match.end() - 1
        close_index = find_matching_parenthesis(source_sql, open_index)
        if close_index == -1:
            continue

        after_table = skip_sql_gap(source_sql, close_index + 1)
        if after_table >= len(source_sql) or source_sql[after_table] != ';':
            continue
        select_start = skip_create_index_statements(source_sql, after_table + 1)
        if not re.match(r'\bSELECT\b', source_sql[select_start:], re.IGNORECASE):
            continue

        target_columns = extract_create_table_columns(source_sql[open_index + 1:close_index])
        select_sql = extract_sql_statement_from(source_sql, select_start)
        select_clause = extract_select_clause(select_sql)
        if not select_clause:
            continue
        _modifier, select_items_sql = split_select_modifier_prefix(select_clause)

        _alias_to_table, table_to_alias = extract_table_alias_map(select_sql)
        expression_map = {}
        for index, item in enumerate(split_sql_csv(select_items_sql)):
            expression, alias = split_expression_alias(item)
            # DataFactory 旧脚本中常见 `CREATE TABLE tmp (...) ; SELECT ...`
            # 形态，临时表真实输出字段由建表列顺序约束；SELECT 别名只作无列清单时兜底。
            target_field = (target_columns[index] if index < len(target_columns) else '') or alias
            if target_field:
                expression_map[target_field.upper()] = normalize_expression_aliases(expression.strip(), table_to_alias)

        if expression_map:
            projection_maps.append({
                'target_table': target_table,
                'expression_map': expression_map,
                'select_sql': select_sql,
                '_projection_kind': 'create_select',
                '_start_index': match.start(),
            })
    return projection_maps


def extract_create_table_as_select_projection_maps(source_sql):
    """提取 CREATE TABLE target AS SELECT 的字段映射。"""
    if not source_sql:
        return []
    source_sql = strip_sql_block_comments(source_sql)

    pattern = (
        r'\bCREATE\s+(?:(?:UNLOGGED|TEMP(?:ORARY)?)\s+)*TABLE\s+'
        r'(?:IF\s+NOT\s+EXISTS\s+)?(?:@?\w+\.)?([A-Z_][A-Z0-9_]*)\s+AS\s+SELECT\b'
    )
    projection_maps = []
    for match in re.finditer(pattern, source_sql, re.IGNORECASE | re.DOTALL):
        target_table = match.group(1).upper()
        select_start = match.end() - len("SELECT")
        select_sql = extract_sql_statement_from(source_sql, select_start)
        select_clause = extract_select_clause(select_sql)
        if not select_clause:
            continue
        _modifier, select_items_sql = split_select_modifier_prefix(select_clause)

        _alias_to_table, table_to_alias = extract_table_alias_map(select_sql)
        expression_map = {}
        select_items = split_sql_csv(select_items_sql)
        has_select_star = False
        for item in select_items:
            expression, alias = split_expression_alias(item)
            if re.fullmatch(r'(?:[A-Z_][A-Z0-9_]*\.)?\*', expression.strip(), re.IGNORECASE):
                has_select_star = True
            target_field = alias or infer_simple_select_output_field(expression)
            if target_field:
                expression_map[target_field.upper()] = normalize_expression_aliases(expression.strip(), table_to_alias)

        if expression_map or has_select_star:
            projection_maps.append({
                'target_table': target_table,
                'expression_map': expression_map,
                'select_sql': select_sql,
                '_projection_kind': 'create_as',
                '_start_index': match.start(),
            })
    return projection_maps


def extract_table_alias_map(select_sql):
    """提取 FROM/JOIN 表与别名，返回 alias->table 和 table->alias。"""
    alias_to_table = {}
    table_to_alias = {}
    if not select_sql:
        return alias_to_table, table_to_alias

    identifier = r'[`"]?([A-Z_][A-Z0-9_]*)[`"]?'
    schema_identifier = r'@?[`"]?([A-Z_][A-Z0-9_]*)[`"]?'
    pattern = (
        rf'\b(?:FROM|JOIN)\s+(?:{schema_identifier}\s*\.\s*)?{identifier}'
        rf'(?:\s+(?:AS\s+)?'
        rf'(?!(?:ON|WHERE|JOIN|LEFT|RIGHT|INNER|FULL|GROUP|ORDER)\b)'
        rf'{identifier})?'
    )
    reserved = {'ON', 'WHERE', 'JOIN', 'LEFT', 'RIGHT', 'INNER', 'FULL', 'GROUP', 'ORDER'}
    matches = []
    alias_tables = defaultdict(set)
    for _schema, table, alias in re.findall(pattern, select_sql, re.IGNORECASE):
        table = table.upper()
        alias = (alias or table).upper()
        if alias in reserved:
            alias = table
        matches.append((table, alias))
        alias_tables[alias].add(table)

    ambiguous_aliases = {alias for alias, tables in alias_tables.items() if len(tables) > 1}
    for table, alias in matches:
        alias_to_table[table] = table
        if alias not in ambiguous_aliases:
            alias_to_table[alias] = table
        effective_alias = '' if alias in ambiguous_aliases else alias
        existing_alias = table_to_alias.get(table)
        if existing_alias is None:
            table_to_alias[table] = effective_alias
        elif existing_alias != effective_alias:
            table_to_alias[table] = ''
    return alias_to_table, table_to_alias


def ambiguous_short_aliases(table_to_alias):
    """返回同一短别名对应多张表的别名，避免跨 UNION 分支串线。"""
    alias_tables = defaultdict(set)
    for table, alias in (table_to_alias or {}).items():
        table_upper = str(table or '').upper()
        alias_upper = str(alias or '').upper()
        if alias_upper and alias_upper != table_upper:
            alias_tables[alias_upper].add(table_upper)
    return {alias for alias, tables in alias_tables.items() if len(tables) > 1}


def normalize_expression_aliases(expression, table_to_alias):
    """把抽取 SQL 中的短别名替换为真实表名别名。"""
    result = expression or ''
    ambiguous_aliases = ambiguous_short_aliases(table_to_alias)
    for table, alias in sorted(table_to_alias.items(), key=lambda item: len(item[1]), reverse=True):
        if alias and alias != table and alias.upper() not in ambiguous_aliases:
            result = re.sub(rf'\b{re.escape(alias)}\.', f'{table}.', result, flags=re.IGNORECASE)
    return unwrap_ignorable_wnbi_wrapper_expression(result)


def normalize_expression_tables_to_aliases(expression, table_to_alias):
    """把表名限定符改写为当前 SELECT 中实际可用的短别名。"""
    result = expression or ''
    for table, alias in sorted(table_to_alias.items(), key=lambda item: len(item[0]), reverse=True):
        if alias and alias != table:
            result = re.sub(rf'\b{re.escape(table)}\.', f'{alias}.', result, flags=re.IGNORECASE)
    return result


def normalize_expression_to_top_level_visible_aliases(expression, select_sql):
    """把表达式限定符改写为当前查询顶层真正可见的表别名。"""
    if not expression or not select_sql:
        return expression
    _alias_to_table, table_to_alias = extract_top_level_table_alias_map(select_sql)
    return normalize_expression_tables_to_aliases(expression, table_to_alias)


def normalize_aggregate_prefixed_qualifiers_to_visible_aliases(expression, alias_to_table, table_to_alias):
    """修正聚合投影化简后误拼到表名前的聚合函数前缀。"""
    result = expression or ''
    if not result or not alias_to_table:
        return result

    visible_qualifiers = set(alias_to_table.keys()) | set(alias_to_table.values())
    aggregate_prefixes = ('COUNT', 'SUM', 'AVG', 'MIN', 'MAX')
    replacements = {}

    def visible_target_for_suffix(suffix):
        suffix = (suffix or '').upper()
        if not suffix or suffix not in alias_to_table:
            return ''
        source_table = alias_to_table.get(suffix, suffix)
        if suffix != source_table:
            return suffix
        alias = table_to_alias.get(source_table, '')
        if alias:
            return alias
        return source_table if table_to_alias.get(source_table) == source_table else ''

    for qualifier in extract_expression_qualifiers(result):
        if qualifier in visible_qualifiers:
            continue
        candidates = []
        for prefix in aggregate_prefixes:
            if not qualifier.startswith(prefix) or len(qualifier) <= len(prefix):
                continue
            suffix = qualifier[len(prefix):]
            for candidate_suffix in (suffix, suffix[1:] if suffix.startswith('_') else ''):
                target = visible_target_for_suffix(candidate_suffix)
                if target:
                    candidates.append(target)
        candidates = ordered_unique_upper(candidates)
        if len(candidates) == 1:
            replacements[qualifier] = candidates[0]

    for source, target in sorted(replacements.items(), key=lambda item: len(item[0]), reverse=True):
        result = re.sub(rf'\b{re.escape(source)}\.', f'{target}.', result, flags=re.IGNORECASE)
    return result


def extract_metric_expression_from_calculation_sql(calculation_sql, value_aliases=None):
    """从计算 SQL 中提取指标值表达式。"""
    value_aliases = {alias.upper() for alias in (value_aliases or [])}
    select_sql = extract_select_from_source_sql(strip_sql_line_comments(calculation_sql))
    select_clause = extract_select_clause(select_sql)
    if not select_clause:
        return ''

    fallback = ''
    for item in split_sql_csv(select_clause):
        expression, alias = split_expression_alias(item)
        expression_upper = expression.upper()
        if alias.upper() in value_aliases:
            return expression.strip()
        if not fallback and re.search(r'\b(SUM|COUNT|AVG|MAX|MIN)\s*\(', expression_upper):
            fallback = expression.strip()
    return fallback


def extract_metric_expression_from_generated_layer_sql(layer_sql, value_alias):
    """从已生成的上一层 SQL 中提取指标值表达式。"""
    expression = extract_metric_expression_from_calculation_sql(
        layer_sql,
        value_aliases=(value_alias, 'BI_VALUE', 'MOLECULE_VALUE', 'VALUE', 'FZ'),
    )
    return strip_balanced_outer_parentheses(expression)


def extract_select_alias_expression_map(select_sql):
    """提取 SELECT 输出别名到表达式的映射。"""
    select_clause = extract_select_clause(select_sql)
    if not select_clause:
        return {}

    expression_map = {}
    for item in split_sql_csv(select_clause):
        expression, alias = split_expression_alias(item)
        if alias and expression:
            expression_map[alias.upper()] = expression.strip()
    return expression_map


def expand_unqualified_aliases_from_layer_sql(expression, layer_sql):
    """把上一层计算 SQL 中的派生字段别名展开为真实表达式。"""
    if not expression or not layer_sql:
        return expression

    result = expression
    alias_maps = [
        extract_select_alias_expression_map(select_sql)
        for select_sql in iter_select_statements(strip_sql_line_comments(layer_sql))
    ]
    reserved_aliases = {
        'AND', 'OR', 'NOT', 'NULL', 'TRUE', 'FALSE', 'CASE', 'WHEN', 'THEN', 'ELSE',
        'END', 'SELECT', 'FROM', 'WHERE', 'GROUP', 'ORDER', 'BY', 'WITHIN',
    }

    for _ in range(5):
        changed = False
        for alias_map in reversed(alias_maps):
            for alias, source_expr in sorted(alias_map.items(), key=lambda item: len(item[0]), reverse=True):
                if alias in reserved_aliases:
                    continue
                if source_expr.strip().upper() == alias:
                    continue
                next_result = re.sub(
                    rf'(?<![.@])\b{re.escape(alias)}\b',
                    lambda _match, expr=source_expr: f'({expr})',
                    result,
                    flags=re.IGNORECASE,
                )
                if next_result != result:
                    result = next_result
                    changed = True
        if not changed:
            break
    return simplify_redundant_expression_parentheses(result)


def extract_primary_table_alias_from_calculation_sql(calculation_sql, table_name):
    """从计算 SQL 中提取指定表的别名。"""
    select_sql = extract_select_from_source_sql(calculation_sql)
    alias = extract_source_table_alias_from_select(select_sql, table_name)
    return (alias or table_name or '').upper()


def normalize_from_join_aliases_to_table_names(sql_tail):
    """将 FROM/JOIN 中的短别名改成表名别名，避免表达式引用不可见表名。"""
    if not sql_tail:
        return sql_tail

    pattern = re.compile(
        r'\b(FROM|JOIN)\s+(?:(@?[A-Z_][A-Z0-9_]*)\.)?([A-Z_][A-Z0-9_]*)'
        r'(?:\s+(?:AS\s+)?'
        r'(?!(?:ON|WHERE|JOIN|LEFT|RIGHT|INNER|FULL|GROUP|ORDER)\b)'
        r'([A-Z_][A-Z0-9_]*))?',
        re.IGNORECASE,
    )
    reserved = {'ON', 'WHERE', 'JOIN', 'LEFT', 'RIGHT', 'INNER', 'FULL', 'GROUP', 'ORDER'}
    table_aliases = {}
    alias_tables = {}
    for match in pattern.finditer(sql_tail):
        table = match.group(3).upper()
        alias = (match.group(4) or table).upper()
        if alias in reserved:
            alias = table
        table_aliases.setdefault(table, set()).add(alias)
        alias_tables.setdefault(alias, set()).add(table)
    duplicate_tables = {table for table, aliases in table_aliases.items() if len(aliases) > 1}
    ambiguous_aliases = {alias for alias, tables in alias_tables.items() if len(tables) > 1}

    def replace(match):
        keyword = match.group(1).upper()
        schema = (match.group(2) or '').upper()
        table = match.group(3).upper()
        alias = (match.group(4) or table).upper()
        if alias in reserved:
            alias = table
        table_ref = f"{schema}.{table}" if schema and not schema.startswith('@') else table
        if alias in ambiguous_aliases and alias != table:
            return f"{keyword} {table_ref} {alias}"
        if table in duplicate_tables and alias != table:
            return f"{keyword} {table_ref} {alias}"
        return f"{keyword} {table_ref} {table}"

    return pattern.sub(replace, sql_tail)


def normalize_datafactory_cte_join_comparisons(sql_tail):
    """旧 DF CTE 链路键来自不同表时类型可能不同，统一用 varchar 做核对 SQL 的等值比较。"""
    if not sql_tail:
        return sql_tail

    field_pattern = '|'.join(re.escape(field) for field in ORG_KEY_JOIN_FIELDS)
    org_operand = rf'(?:[A-Z_][A-Z0-9_]*\.)?(?:{field_pattern})'
    temp_operand = r'TMP_[A-Z0-9_]+\.[A-Z_][A-Z0-9_]*'
    pattern = re.compile(
        rf'\b({org_operand}|{temp_operand})\s*=\s*({org_operand}|{temp_operand})\b',
        re.IGNORECASE,
    )

    def replace(match):
        left = match.group(1)
        right = match.group(2)
        left_is_temp = left.upper().startswith('TMP_')
        right_is_temp = right.upper().startswith('TMP_')
        left_is_org_key = left.rsplit('.', 1)[-1].upper() in ORG_KEY_JOIN_FIELDS
        right_is_org_key = right.rsplit('.', 1)[-1].upper() in ORG_KEY_JOIN_FIELDS
        if not ((left_is_temp and right_is_temp) or (left_is_org_key and right_is_org_key)):
            return match.group(0)
        return f"CAST({left} AS varchar) = CAST({right} AS varchar)"

    return pattern.sub(replace, sql_tail)


NUMERIC_TEXT_SQL_PATTERN = r'^[+-]?([0-9]+([.][0-9]*)?|[.][0-9]+)$'
TARGET_VALUE_OPERAND_PATTERN = r'(?:[A-Z_][A-Z0-9_]*\.)?TARGET_VALUE'
SIMPLE_SQL_OPERAND_PATTERN = r'(?:[A-Z_][A-Z0-9_]*\.)?[A-Z_][A-Z0-9_]*'


def render_safe_numeric_text_operand(expression):
    """把文本阈值安全转换为 numeric，非数值文本返回 NULL 避免执行报错。"""
    operand = strip_balanced_outer_parentheses((expression or '').strip())
    text_operand = f"BTRIM(CAST({operand} AS text))"
    return (
        "CASE\n"
        f"            WHEN {text_operand} ~ '{NUMERIC_TEXT_SQL_PATTERN}'\n"
        f"            THEN {text_operand}::numeric\n"
        "            ELSE NULL\n"
        "        END"
    )


def normalize_target_value_numeric_comparisons(expression):
    """TARGET_VALUE 等文本阈值参与大小比较时，先校验再转 numeric。"""
    if not expression or 'TARGET_VALUE' not in expression.upper():
        return expression

    cast_pattern = re.compile(
        rf'\bCAST\s*\(\s*(?P<operand>{TARGET_VALUE_OPERAND_PATTERN})\s+AS\s+'
        r'NUMERIC(?:\s*\([^)]*\))?\s*\)',
        re.IGNORECASE,
    )
    shorthand_cast_pattern = re.compile(
        rf'(?P<operand>{TARGET_VALUE_OPERAND_PATTERN})::\s*NUMERIC(?:\s*\([^)]*\))?',
        re.IGNORECASE,
    )
    right_pattern = re.compile(
        rf'(?P<left>{SIMPLE_SQL_OPERAND_PATTERN})\s*(?P<op>>=|<=|>|<)\s*'
        rf'(?P<right>{TARGET_VALUE_OPERAND_PATTERN})\b',
        re.IGNORECASE,
    )
    left_pattern = re.compile(
        rf'\b(?P<left>{TARGET_VALUE_OPERAND_PATTERN})\s*(?P<op>>=|<=|>|<)\s*'
        rf'(?P<right>{SIMPLE_SQL_OPERAND_PATTERN})',
        re.IGNORECASE,
    )

    def replace_right(match):
        right = match.group('right')
        return (
            f"{match.group('left')} {match.group('op')} "
            f"{render_safe_numeric_text_operand(right)}"
        )

    def replace_left(match):
        left = match.group('left')
        return (
            f"{render_safe_numeric_text_operand(left)} {match.group('op')} "
            f"{match.group('right')}"
        )

    normalized = cast_pattern.sub(
        lambda match: render_safe_numeric_text_operand(match.group('operand')),
        expression,
    )
    normalized = shorthand_cast_pattern.sub(
        lambda match: render_safe_numeric_text_operand(match.group('operand')),
        normalized,
    )
    return left_pattern.sub(replace_left, right_pattern.sub(replace_right, normalized))


def strip_grouping_tail(sql_tail):
    """仅保留 source SELECT 的 FROM/JOIN/WHERE，去掉顶层 GROUP/HAVING/ORDER。"""
    if not sql_tail:
        return sql_tail

    depth = 0
    quote = None
    i = 0
    while i < len(sql_tail):
        char = sql_tail[i]
        if quote:
            if char == quote:
                if i + 1 < len(sql_tail) and sql_tail[i + 1] == quote:
                    i += 1
                else:
                    quote = None
        elif char in ("'", '"'):
            quote = char
        elif char == '(':
            depth += 1
        elif char == ')' and depth > 0:
            depth -= 1
        elif depth == 0 and SQL_CLAUSE_KEYWORDS_RE.match(sql_tail, i):
            return sql_tail[:i].rstrip()
        i += 1
    return sql_tail


def strip_unbounded_top_level_order_by(sql_tail, source_select_sql=''):
    """删除派生聚合中不影响结果的顶层排序，同时保留有界/去重排序语义。"""
    if not sql_tail:
        return sql_tail

    select_modifier = extract_select_modifier_prefix(source_select_sql or '')
    if re.match(r'(?is)^DISTINCT\s+ON\b', select_modifier or ''):
        return sql_tail

    order_start = find_top_level_keyword(sql_tail, 0, (r'\bORDER\s+BY\b',))
    if order_start == -1:
        return sql_tail

    semantic_suffix_start = find_top_level_keyword(
        sql_tail,
        order_start + len('ORDER BY'),
        (
            r'\bLIMIT\b',
            r'\bOFFSET\b',
            r'\bFETCH\b',
            r'\bFOR\s+(?:UPDATE|NO\s+KEY\s+UPDATE|SHARE|KEY\s+SHARE)\b',
        ),
    )
    if semantic_suffix_start != -1:
        return sql_tail
    return sql_tail[:order_start].rstrip()


def iter_select_statements(sql_text):
    """按出现顺序提取 SQL 文本里的 SELECT 语句。"""
    if not sql_text:
        return []
    statements = []
    for match in re.finditer(r'\bSELECT\b', sql_text, re.IGNORECASE):
        statements.append(extract_sql_statement_from(sql_text, match.start()))
    return statements


def iter_parenthesized_select_statements(sql_text):
    """提取括号包裹的派生 SELECT，避免把外层别名带进子查询。"""
    if not sql_text:
        return []
    statements = []
    for match in re.finditer(r'\(', sql_text):
        open_index = match.start()
        inner_start = skip_sql_gap(sql_text, open_index + 1)
        if not re.match(r'\bSELECT\b', sql_text[inner_start:], re.IGNORECASE):
            continue
        close_index = find_matching_parenthesis(sql_text, open_index)
        if close_index == -1:
            continue
        statements.append(sql_text[inner_start:close_index].strip())
    return statements


def extract_expression_qualifiers(expression):
    """提取表达式中 table_or_alias.field 的限定名前缀。"""
    return ordered_unique_upper(
        match
        for match in re.findall(r'\b([A-Z_][A-Z0-9_]*)\.[A-Z_][A-Z0-9_]*\b', expression or '', re.IGNORECASE)
    )


def extract_required_fields_for_derived_alias(expression, derived_alias):
    """从表达式中按派生表别名收集实际引用字段。"""
    alias = (derived_alias or '').upper()
    if not expression or not alias:
        return []
    return ordered_unique_upper(
        field
        for qualifier, field in re.findall(
            r'\b([A-Z_][A-Z0-9_]*)\.([A-Z_][A-Z0-9_]*)\b',
            expression or '',
            re.IGNORECASE,
        )
        if qualifier.upper() == alias
    )


def trim_top_level_derived_source_select_outputs(select_sql, derived_alias, required_fields):
    """裁剪顶层 FROM 派生表的输出列，并删除只服务被裁剪列的 LEFT JOIN。"""
    required_fields = ordered_unique_upper(required_fields or [])
    if not select_sql or not derived_alias or not required_fields:
        return select_sql

    span = find_select_clause_span(select_sql)
    if not span:
        return select_sql
    from_start = find_top_level_keyword(select_sql, span[1], (r'\bFROM\b',))
    if from_start == -1:
        return select_sql
    derived_start = skip_sql_gap(select_sql, from_start + len('FROM'))
    if derived_start >= len(select_sql) or select_sql[derived_start] != '(':
        return select_sql
    derived_end = find_matching_parenthesis(select_sql, derived_start)
    if derived_end == -1:
        return select_sql
    alias_match = re.match(
        r'\s*(?:AS\s+)?([A-Z_][A-Z0-9_]*)\b',
        select_sql[derived_end + 1:],
        re.IGNORECASE,
    )
    if not alias_match or alias_match.group(1).upper() != derived_alias.upper():
        return select_sql

    inner_select = select_sql[derived_start + 1:derived_end].strip()
    expression_map = extract_select_expression_map_from_select(inner_select)
    if not expression_map or missing_projection_fields(expression_map, required_fields):
        return select_sql
    trimmed_inner = render_select_with_required_fields(inner_select, expression_map, required_fields)
    if not trimmed_inner:
        return select_sql
    trimmed_inner = drop_unused_left_joins_for_select_outputs(trimmed_inner)
    return f"{select_sql[:derived_start + 1]}\n{trimmed_inner}\n{select_sql[derived_end:]}"


def select_source_tables(select_sql):
    """提取 SELECT 的真实 FROM/JOIN 表名和顶层可见派生别名。"""
    alias_to_table, _table_to_alias = extract_table_alias_map(select_sql)
    top_alias_to_table, _top_table_to_alias = extract_top_level_table_alias_map(select_sql)
    return set(alias_to_table.values()) | set(top_alias_to_table.keys()) | set(top_alias_to_table.values())


def extract_top_level_table_alias_map(select_sql):
    """提取顶层 FROM/JOIN 可见的表与派生表别名。"""
    alias_to_table = {}
    table_to_alias = {}
    span = find_select_clause_span(select_sql)
    if not span:
        return alias_to_table, table_to_alias

    top_level_tail = mask_parenthesized_sql(select_sql[span[1]:])
    alias_to_table, table_to_alias = extract_table_alias_map(top_level_tail)

    from_start = find_top_level_keyword(select_sql, span[1], (r'\bFROM\b',))
    if from_start != -1:
        rest_start = skip_sql_gap(select_sql, from_start + len('FROM'))
        if rest_start < len(select_sql) and select_sql[rest_start] == '(':
            rest_end = find_matching_parenthesis(select_sql, rest_start)
            if rest_end != -1:
                alias_match = re.match(
                    r'\s*(?:AS\s+)?([A-Z_][A-Z0-9_]*)\b',
                    select_sql[rest_end + 1:],
                    re.IGNORECASE,
                )
                if alias_match:
                    alias = alias_match.group(1).upper()
                    alias_to_table[alias] = alias
                    table_to_alias.setdefault(alias, alias)

    for start, end in iter_top_level_join_spans(select_sql, span[1]):
        join_sql = select_sql[start:end]
        rest_match = re.match(
            r'\s*(?:LEFT\s+JOIN|RIGHT\s+JOIN|INNER\s+JOIN|FULL\s+JOIN|JOIN)\s+',
            join_sql,
            re.IGNORECASE,
        )
        if not rest_match or not join_sql[rest_match.end():].lstrip().startswith('('):
            continue
        alias = parse_top_level_join_alias(join_sql)
        if alias:
            alias_to_table[alias] = alias
            table_to_alias.setdefault(alias, alias)
    return alias_to_table, table_to_alias


def mask_parenthesized_sql(sql_text):
    """屏蔽括号内部内容，用于只分析顶层 FROM/JOIN 作用域。"""
    if not sql_text:
        return ''
    chars = []
    depth = 0
    quote = None
    for char in sql_text:
        if quote:
            chars.append(' ' if depth else char)
            if char == quote:
                quote = None
            continue
        if char in ("'", '"'):
            quote = char
            chars.append(' ' if depth else char)
        elif char == '(':
            depth += 1
            chars.append(char)
        elif char == ')' and depth > 0:
            depth -= 1
            chars.append(char)
        else:
            chars.append(' ' if depth else char)
    return ''.join(chars)


def select_top_level_source_tables(select_sql):
    """提取顶层 FROM/JOIN 的真实表名，忽略派生表内部来源。"""
    span = find_select_clause_span(select_sql)
    if not span:
        return set()
    top_level_tail = mask_parenthesized_sql(select_sql[span[1]:])
    alias_to_table, _table_to_alias = extract_table_alias_map(top_level_tail)
    return set(alias_to_table.values())


def projected_expression_visible_in_top_level_scope(select_sql, projected_expression):
    """判断投影表达式引用的表是否在候选 SELECT 顶层作用域可见。"""
    qualifiers = extract_expression_qualifiers(projected_expression)
    if not qualifiers:
        return True
    alias_to_table, _table_to_alias = extract_top_level_table_alias_map(select_sql)
    source_tables = set(alias_to_table.values())
    for qualifier in qualifiers:
        qualifier = qualifier.upper()
        if qualifier in alias_to_table:
            continue
        if qualifier in source_tables:
            continue
        return False
    return True


def extract_top_level_derived_aliases(select_sql):
    """提取顶层 FROM/JOIN 派生查询别名，不包含普通物理表同名别名。"""
    aliases = set()
    span = find_select_clause_span(select_sql)
    if not span:
        return aliases

    from_start = find_top_level_keyword(select_sql, span[1], (r'\bFROM\b',))
    if from_start != -1:
        rest_start = skip_sql_gap(select_sql, from_start + len('FROM'))
        if rest_start < len(select_sql) and select_sql[rest_start] == '(':
            rest_end = find_matching_parenthesis(select_sql, rest_start)
            if rest_end != -1:
                alias_match = re.match(
                    r'\s*(?:AS\s+)?([A-Z_][A-Z0-9_]*)\b',
                    select_sql[rest_end + 1:],
                    re.IGNORECASE,
                )
                if alias_match:
                    aliases.add(alias_match.group(1).upper())

    for start, end in iter_top_level_join_spans(select_sql, span[1]):
        join_sql = select_sql[start:end]
        join_match = re.match(
            r'\s*(?:LEFT\s+JOIN|RIGHT\s+JOIN|INNER\s+JOIN|FULL\s+JOIN|JOIN)\s+',
            join_sql,
            re.IGNORECASE,
        )
        if not join_match or not join_sql[join_match.end():].lstrip().startswith('('):
            continue
        alias = parse_top_level_join_alias(join_sql)
        if alias:
            aliases.add(alias.upper())

    return aliases


def choose_source_table_for_projected_expression(select_sql, projected_expression, default_table):
    """按已投影表达式里的限定表选择真实来源表。"""
    default_table = (default_table or '').upper()
    if not select_sql or not projected_expression:
        return default_table

    alias_to_table, _table_to_alias = extract_table_alias_map(select_sql)
    top_level_derived_aliases = extract_top_level_derived_aliases(select_sql)
    source_tables = select_source_tables(select_sql)
    qualifier_tables = ordered_unique_upper(
        alias_to_table.get(qualifier.upper(), qualifier.upper())
        for qualifier in extract_expression_qualifiers(projected_expression)
    )
    candidates = [
        table
        for table in qualifier_tables
        if table in source_tables and table not in top_level_derived_aliases
    ]
    if len(candidates) == 1:
        return candidates[0]
    return default_table


def select_uses_temp_sources(select_sql):
    """判断 SELECT 的 FROM/JOIN 是否依赖临时表。"""
    if not select_sql:
        return False
    pattern = (
        r'\b(?:FROM|JOIN)\s+'
        r'(?:(@?[`"]?[A-Z_][A-Z0-9_]*[`"]?)\s*\.\s*)?'
        r'[`"]?([A-Z_][A-Z0-9_]*)[`"]?\b'
    )
    for schema, table in re.findall(pattern, select_sql, re.IGNORECASE):
        schema = normalize_sql_identifier(schema).lstrip('@')
        table = normalize_sql_identifier(table)
        if schema in {'TMP', 'TEMP'} or table.startswith(('TMP_', 'TEMP_')):
            return True
    return False


def first_source_is_temp_table(select_sql):
    """判断 SELECT 的顶层 FROM 主来源是否为临时表。"""
    span = find_select_clause_span(select_sql)
    if not span:
        return False
    tail = select_sql[span[1]:]
    match = re.search(
        r'\bFROM\s+'
        r'(?:(@?[`"]?[A-Z_][A-Z0-9_]*[`"]?)\s*\.\s*)?'
        r'[`"]?([A-Z_][A-Z0-9_]*)[`"]?\b',
        tail,
        re.IGNORECASE,
    )
    if not match:
        return False
    return is_temp_table_ref(match.group(1), match.group(2))


def is_temp_table_ref(schema, table):
    """判断表引用是否为 TMP/TEMP 临时表。"""
    schema = normalize_sql_identifier(schema).lstrip('@')
    table = normalize_sql_identifier(table)
    return schema in {'TMP', 'TEMP'} or table.startswith(('TMP_', 'TEMP_'))


def extract_temp_source_aliases(select_sql):
    """提取 SELECT 的临时表来源及别名。"""
    if not select_sql:
        return []

    pattern = (
        r'\b(?:FROM|JOIN)\s+'
        r'(?:(@?[`"]?[A-Z_][A-Z0-9_]*[`"]?)\s*\.\s*)?'
        r'[`"]?([A-Z_][A-Z0-9_]*)[`"]?\b'
        r'(?:\s+(?:AS\s+)?([A-Z_][A-Z0-9_]*))?'
    )
    reserved = {'ON', 'WHERE', 'JOIN', 'LEFT', 'RIGHT', 'INNER', 'FULL', 'GROUP', 'ORDER'}
    aliases = []
    seen = set()
    for schema, table, alias in re.findall(pattern, select_sql, re.IGNORECASE):
        table = normalize_sql_identifier(table)
        alias = normalize_sql_identifier(alias or table)
        if alias in reserved:
            alias = table
        if not is_temp_table_ref(schema, table):
            continue
        key = (table, alias)
        if key in seen:
            continue
        seen.add(key)
        aliases.append({
            'schema': normalize_sql_identifier(schema).lstrip('@'),
            'table': table,
            'alias': alias,
        })
    return aliases


def source_sql_defines_table(source_sql, table_name):
    """判断 source_sql 是否包含指定表的 CREATE TABLE 或 INSERT INTO 定义。"""
    if not source_sql or not table_name:
        return False
    table_name = normalize_sql_identifier(table_name)
    pattern = (
        r'\b(?:CREATE\s+(?:(?:UNLOGGED|TEMP(?:ORARY)?)\s+)*TABLE|INSERT\s+INTO)\s+'
        r'(?:@?[`"]?[A-Z_][A-Z0-9_]*[`"]?\s*\.\s*)?'
        r'[`"]?' + re.escape(table_name) + r'[`"]?\b'
    )
    return bool(re.search(pattern, source_sql, re.IGNORECASE))


def find_top_level_keyword(sql_text, start, keyword_patterns):
    """从 start 起查找顶层关键字位置。"""
    compiled_patterns = [re.compile(pattern, re.IGNORECASE) for pattern in keyword_patterns]
    depth = 0
    quote = None
    i = start
    while i < len(sql_text):
        char = sql_text[i]
        if quote:
            if char == quote:
                if i + 1 < len(sql_text) and sql_text[i + 1] == quote:
                    i += 1
                else:
                    quote = None
        elif char in ("'", '"'):
            quote = char
        elif sql_text.startswith('--', i):
            line_end = sql_text.find('\n', i + 2)
            if line_end == -1:
                break
            i = line_end
            continue
        elif sql_text.startswith('/*', i):
            comment_end = sql_text.find('*/', i + 2)
            if comment_end == -1:
                break
            i = comment_end + 2
            continue
        elif char == '(':
            depth += 1
        elif char == ')' and depth > 0:
            depth -= 1
        elif depth == 0:
            for pattern in compiled_patterns:
                if pattern.match(sql_text, i):
                    return i
        i += 1
    return -1


def select_has_top_level_union(select_sql):
    """判断 SELECT 语句顶层是否为 UNION/UNION ALL 复合查询。"""
    select_span = find_top_level_select_span(select_sql)
    if not select_span:
        return False
    return find_top_level_keyword(
        select_sql,
        select_span[1],
        (r'\bUNION(?:\s+ALL)?\b',),
    ) != -1


def split_top_level_and_conditions(condition_sql):
    """按顶层 AND 拆分 ON/WHERE 条件。"""
    if not condition_sql:
        return []

    conditions = []
    start = 0
    depth = 0
    quote = None
    between_pending = False
    i = 0
    while i < len(condition_sql):
        char = condition_sql[i]
        if quote:
            if char == quote:
                if i + 1 < len(condition_sql) and condition_sql[i + 1] == quote:
                    i += 1
                else:
                    quote = None
        elif char in ("'", '"'):
            quote = char
        elif char == '(':
            depth += 1
        elif char == ')' and depth > 0:
            depth -= 1
        elif depth == 0 and SQL_BETWEEN_KEYWORD_RE.match(condition_sql, i):
            between_pending = True
        elif depth == 0 and SQL_AND_KEYWORD_RE.match(condition_sql, i):
            if between_pending:
                between_pending = False
                i += 2
                continue
            part = condition_sql[start:i].strip()
            if part:
                conditions.append(part)
            i += 2
            start = i + 1
        i += 1

    tail = condition_sql[start:].strip()
    if tail:
        conditions.append(tail)
    return conditions


def split_top_level_boolean_conditions(condition_sql):
    """按顶层 AND/OR 拆分 WHERE 条件，保留每段前置连接词。"""
    if not condition_sql:
        return []

    conditions = []
    start = 0
    depth = 0
    quote = None
    connector = ''
    between_pending = False
    i = 0
    while i < len(condition_sql):
        char = condition_sql[i]
        if quote:
            if char == quote:
                if i + 1 < len(condition_sql) and condition_sql[i + 1] == quote:
                    i += 1
                else:
                    quote = None
        elif char in ("'", '"'):
            quote = char
        elif char == '(':
            depth += 1
        elif char == ')' and depth > 0:
            depth -= 1
        elif depth == 0:
            if SQL_BETWEEN_KEYWORD_RE.match(condition_sql, i):
                between_pending = True
                i += 1
                continue
            match = SQL_BOOLEAN_CONNECTOR_RE.match(condition_sql, i)
            if match:
                if between_pending and match.group(1).upper() == 'AND':
                    between_pending = False
                    i = match.end()
                    continue
                part = condition_sql[start:i].strip()
                if part:
                    conditions.append((connector, part))
                connector = match.group(1).upper()
                i = match.end()
                start = i
                continue
        i += 1

    tail = condition_sql[start:].strip()
    if tail:
        conditions.append((connector, tail))
    return conditions


def build_temp_anchor_join_resolution(on_clause, temp_alias, anchor_alias):
    """解析 temp 主键表 JOIN，返回键替换映射和可保留的真实表侧过滤条件。"""
    replacements = {}
    anchor_filters = []
    temp_alias = temp_alias.upper()
    anchor_alias = anchor_alias.upper()
    equality_pattern = (
        r'^\s*([A-Z_][A-Z0-9_]*)\.([A-Z_][A-Z0-9_]*)\s*=\s*'
        r'([A-Z_][A-Z0-9_]*)\.([A-Z_][A-Z0-9_]*)\s*$'
    )
    for condition in split_top_level_and_conditions(on_clause):
        match = re.match(equality_pattern, condition, re.IGNORECASE)
        if not match:
            qualifiers = set(extract_expression_qualifiers(condition))
            if temp_alias in qualifiers:
                return {}, []
            if qualifiers and not qualifiers.issubset({anchor_alias}):
                return {}, []
            anchor_filters.append(condition)
            continue

        left_alias, left_field, right_alias, right_field = [part.upper() for part in match.groups()]
        if left_alias == temp_alias and right_alias == anchor_alias:
            replacements[f'{left_alias}.{left_field}'] = f'{right_alias}.{right_field}'
        elif right_alias == temp_alias and left_alias == anchor_alias:
            replacements[f'{right_alias}.{right_field}'] = f'{left_alias}.{left_field}'
        else:
            qualifiers = set(extract_expression_qualifiers(condition))
            if temp_alias in qualifiers:
                return {}, []
            if qualifiers and not qualifiers.issubset({anchor_alias}):
                return {}, []
            anchor_filters.append(condition)
    return replacements, anchor_filters


def build_temp_to_anchor_replacements(on_clause, temp_alias, anchor_alias):
    """从 temp 主键表与真实表的等值 JOIN 中提取 temp.field -> anchor.field 映射。"""
    replacements, _anchor_filters = build_temp_anchor_join_resolution(on_clause, temp_alias, anchor_alias)
    return replacements


def replace_qualified_refs(expression, replacements):
    """按 qualified name 精确替换表达式中的字段引用。"""
    result = expression or ''
    for source_ref, target_ref in sorted(replacements.items(), key=lambda item: len(item[0]), reverse=True):
        result = re.sub(
            rf'\b{re.escape(source_ref)}\b',
            target_ref,
            result,
            flags=re.IGNORECASE,
        )
    return result


def add_same_name_temp_anchor_replacements(sql_text, temp_alias, anchor_alias, replacements):
    """补充 TMP.FIELD -> anchor.FIELD 的同名键替换。"""
    temp_alias = (temp_alias or '').upper()
    anchor_alias = (anchor_alias or '').upper()
    if not sql_text or not temp_alias or not anchor_alias:
        return replacements

    result = dict(replacements or {})
    for field in ordered_unique_upper(
        re.findall(rf'\b{re.escape(temp_alias)}\.([A-Z_][A-Z0-9_]*)\b', sql_text, re.IGNORECASE)
    ):
        result.setdefault(f'{temp_alias}.{field}', f'{anchor_alias}.{field}')
    return result


def alias_from_table_ref(table_ref):
    """无显式别名时，使用表名作为默认别名。"""
    if not table_ref:
        return ''
    return table_ref.split('.')[-1].strip('"').upper()


def drop_unused_temp_joins(select_sql, required_aliases):
    """删除不参与指标表达式的临时表 JOIN。"""
    if not select_sql:
        return select_sql
    required_aliases = {alias.upper() for alias in (required_aliases or [])}

    join_pattern = re.compile(
        r'\b(?:LEFT\s+JOIN|RIGHT\s+JOIN|INNER\s+JOIN|FULL\s+JOIN|JOIN)\s+'
        r'(?:(@?[A-Z_][A-Z0-9_]*)\.)?([A-Z_][A-Z0-9_]*)\b'
        r'(?:\s+(?:AS\s+)?([A-Z_][A-Z0-9_]*))?',
        re.IGNORECASE,
    )
    pieces = []
    last = 0
    for match in join_pattern.finditer(select_sql):
        schema, table, alias = match.group(1), match.group(2), match.group(3)
        table = table.upper()
        alias = (alias or table).upper()
        if alias in {'ON', 'WHERE', 'JOIN', 'LEFT', 'RIGHT', 'INNER', 'FULL', 'GROUP', 'ORDER'}:
            alias = table
        if not is_temp_table_ref(schema, table) or alias in required_aliases:
            continue
        join_end = find_top_level_keyword(
            select_sql,
            match.end(),
            (
                r'\bLEFT\s+JOIN\b',
                r'\bRIGHT\s+JOIN\b',
                r'\bINNER\s+JOIN\b',
                r'\bFULL\s+JOIN\b',
                r'\bJOIN\b',
                r'\bWHERE\b',
                r'\bGROUP\s+BY\b',
                r'\bHAVING\b',
                r'\bORDER\s+BY\b',
                r';',
            ),
        )
        if join_end == -1:
            join_end = len(select_sql)
        pieces.append(select_sql[last:match.start()])
        last = join_end

    if not pieces:
        return select_sql
    pieces.append(select_sql[last:])
    return ''.join(pieces)


def parse_top_level_join_alias(join_sql):
    """提取顶层 JOIN 片段的右表别名，支持普通表和派生表。"""
    if not join_sql:
        return ''
    match = re.match(
        r'\s*(?:LEFT\s+JOIN|RIGHT\s+JOIN|INNER\s+JOIN|FULL\s+JOIN|JOIN)\s+',
        join_sql,
        re.IGNORECASE,
    )
    if not match:
        return ''
    rest = join_sql[match.end():].lstrip()
    reserved = {'ON', 'WHERE', 'JOIN', 'LEFT', 'RIGHT', 'INNER', 'FULL', 'GROUP', 'ORDER'}
    if rest.startswith('('):
        depth = 0
        quote = None
        end_index = -1
        for index, char in enumerate(rest):
            if quote:
                if char == quote:
                    quote = None
            elif char in ("'", '"'):
                quote = char
            elif char == '(':
                depth += 1
            elif char == ')':
                depth -= 1
                if depth == 0:
                    end_index = index + 1
                    break
        if end_index < 0:
            return ''
        alias_match = re.match(r'\s*(?:AS\s+)?([A-Z_][A-Z0-9_]*)\b', rest[end_index:], re.IGNORECASE)
        return alias_match.group(1).upper() if alias_match else ''

    table_match = re.match(
        r'(?:(@?[A-Z_][A-Z0-9_]*)\.)?([A-Z_][A-Z0-9_]*)(?:\s+(?:AS\s+)?([A-Z_][A-Z0-9_]*))?',
        rest,
        re.IGNORECASE,
    )
    if not table_match:
        return ''
    table = table_match.group(2).upper()
    alias = (table_match.group(3) or table).upper()
    return table if alias in reserved else alias


def iter_top_level_join_spans(sql_text, start):
    """按顺序返回顶层 JOIN 片段的 (start, end)。"""
    join_patterns = (
        r'\bLEFT\s+JOIN\b',
        r'\bRIGHT\s+JOIN\b',
        r'\bINNER\s+JOIN\b',
        r'\bFULL\s+JOIN\b',
        r'\bJOIN\b',
    )
    clause_patterns = join_patterns + (
        r'\bWHERE\b',
        r'\bGROUP\s+BY\b',
        r'\bHAVING\b',
        r'\bORDER\s+BY\b',
        r'\bLIMIT\b',
        r';',
    )
    spans = []
    cursor = start
    while True:
        join_start = find_top_level_keyword(sql_text, cursor, join_patterns)
        if join_start == -1:
            break
        current_join = None
        for pattern in join_patterns:
            current_join = re.match(pattern, sql_text[join_start:], re.IGNORECASE)
            if current_join:
                break
        next_start = join_start + (current_join.end() if current_join else 1)
        join_end = find_top_level_keyword(sql_text, next_start, clause_patterns)
        if join_end == -1:
            join_end = len(sql_text)
        spans.append((join_start, join_end))
        cursor = join_end
    return spans


def top_level_where_qualifiers(select_sql, from_index):
    """提取顶层 WHERE 条件里引用的别名。"""
    where_start = find_top_level_keyword(select_sql, from_index, (r'\bWHERE\b',))
    if where_start == -1:
        return set()
    where_end = find_top_level_keyword(
        select_sql,
        where_start + 1,
        (r'\bGROUP\s+BY\b', r'\bHAVING\b', r'\bORDER\s+BY\b', r'\bLIMIT\b', r';'),
    )
    if where_end == -1:
        where_end = len(select_sql)
    return set(extract_expression_qualifiers(select_sql[where_start:where_end]))


def drop_unused_left_joins_for_projected_expression(select_sql, projected_expression, drop_join_predicate=None):
    """删除未参与指标表达式、过滤条件和保留 JOIN 条件的顶层 LEFT JOIN。"""
    span = find_select_clause_span(select_sql)
    if not select_sql or not span:
        return select_sql

    join_spans = iter_top_level_join_spans(select_sql, span[1])
    if not join_spans:
        return select_sql

    joins = []
    for start, end in join_spans:
        join_sql = select_sql[start:end]
        alias = parse_top_level_join_alias(join_sql)
        joins.append({
            'start': start,
            'end': end,
            'sql': join_sql,
            'alias': alias,
            'is_left': bool(re.match(r'\s*LEFT\s+JOIN\b', join_sql, re.IGNORECASE)),
        })

    top_level_tail = mask_parenthesized_sql(select_sql[span[1]:])
    alias_to_table, table_to_alias = extract_table_alias_map(top_level_tail)

    def expand_visible_qualifiers(qualifiers):
        expanded = set()
        for qualifier in qualifiers:
            qualifier = qualifier.upper()
            expanded.add(qualifier)
            table = alias_to_table.get(qualifier)
            if table:
                expanded.add(table)
            alias = table_to_alias.get(qualifier)
            if alias:
                expanded.add(alias)
        return expanded

    required_aliases = expand_visible_qualifiers(extract_expression_qualifiers(projected_expression))
    required_aliases.update(expand_visible_qualifiers(top_level_where_qualifiers(select_sql, span[1])))

    changed = True
    while changed:
        changed = False
        for join in joins:
            if not join['alias']:
                continue
            if not join['is_left'] or join['alias'] in required_aliases:
                before = set(required_aliases)
                if not join['is_left']:
                    required_aliases.add(join['alias'])
                required_aliases.update(extract_expression_qualifiers(join['sql']))
                changed = changed or before != required_aliases

    pieces = []
    last = 0
    dropped = False
    for join in joins:
        if (
            join['is_left']
            and join['alias']
            and join['alias'] not in required_aliases
            and (drop_join_predicate is None or drop_join_predicate(join, alias_to_table))
        ):
            pieces.append(select_sql[last:join['start']])
            last = join['end']
            dropped = True
    if not dropped:
        return select_sql
    pieces.append(select_sql[last:])
    return ''.join(pieces)


def drop_unused_dimension_left_joins_for_projected_expression(select_sql, projected_expression):
    """删除直接 HDW 反推中当前指标未引用的 DIM_* 维表 LEFT JOIN。"""
    def is_dimension_join(join, alias_to_table):
        alias = (join.get('alias') or '').upper()
        table = (alias_to_table.get(alias, alias) or '').upper()
        return alias.startswith('DIM_') or table.startswith('DIM_')

    return drop_unused_left_joins_for_projected_expression(
        select_sql,
        projected_expression,
        drop_join_predicate=is_dimension_join,
    )


def rewrite_hdw_dim_time_snapshot_cross_join(sql_text):
    """把 HDW 中不可用的 DIM_TIME 快照展开改写为查询窗口日期序列。"""
    if not sql_text or 'DIM_TIME' not in sql_text.upper():
        return sql_text
    if '@kssj' not in sql_text or '@jssj' not in sql_text:
        return sql_text
    if not re.search(r'(?i)\bDIM_TIME\s*\.\s*TIME_KEY\b', sql_text):
        return sql_text

    cross_join_pattern = re.compile(
        r'(?is),\s*'
        r'(?:(?:@?[A-Z_][A-Z0-9_]*)\s*\.\s*)?'
        r'DIM_TIME\b(?!\s*\.)'
        r'(?:\s+(?:AS\s+)?DIM_TIME\b)?'
    )
    if not cross_join_pattern.search(sql_text):
        return sql_text

    replacement = (
        " CROSS JOIN (\n"
        "SELECT GENERATE_SERIES(\n"
        "    CAST(@kssj AS date),\n"
        "    LEAST(CAST(@jssj AS date), CURRENT_DATE),\n"
        "    INTERVAL '1 day'\n"
        ")::date AS TIME_KEY\n"
        ") DIM_TIME"
    )
    return cross_join_pattern.sub(replacement, sql_text)


def parse_simple_dimension_table_join(join_sql):
    """解析顶层普通 DIM_* JOIN，派生表 JOIN 返回空。"""
    if not join_sql:
        return {}
    match = re.match(
        r'(?is)^(?P<leading>\s*)'
        r'(?P<join_type>(?:LEFT|RIGHT|INNER|FULL)\s+JOIN|JOIN)\s+'
        r'(?:(?P<schema>@?[A-Z_][A-Z0-9_]*)\s*\.\s*)?'
        r'(?P<table>DIM_[A-Z0-9_]*)'
        r'(?:\s+(?:AS\s+)?'
        r'(?P<alias>(?!(?:ON|WHERE|JOIN|LEFT|RIGHT|INNER|FULL|GROUP|ORDER)\b)[A-Z_][A-Z0-9_]*))?',
        join_sql,
    )
    if not match:
        return {}
    table = normalize_sql_identifier(match.group('table'))
    alias = normalize_sql_identifier(match.group('alias') or table)
    return {
        'leading': match.group('leading') or '',
        'join_type': re.sub(r'\s+', ' ', match.group('join_type').upper()),
        'table': table,
        'alias': alias,
        'rest': join_sql[match.end():],
    }


def dimension_join_required_fields(alias, projected_expression, join_sql):
    """提取替换 DIM JOIN 派生表必须输出的字段。"""
    alias = normalize_sql_identifier(alias)
    if not alias:
        return []
    fields = [
        field
        for qualifier, field in extract_ordered_qualified_field_pairs(projected_expression or '')
        if qualifier == alias
    ]
    fields.extend(
        field
        for qualifier, field in extract_ordered_qualified_field_pairs(join_sql or '')
        if qualifier == alias
    )
    return ordered_unique_upper(fields)


def find_dimension_hdw_source_select_for_fields(source_sql, dimension_table, required_fields):
    """为 DIM source_sql 选择不再引用 DIM_* 表的真实 HDW 来源 SELECT。"""
    required_fields = ordered_unique_upper(required_fields or [])
    if not source_sql or not dimension_table or not required_fields:
        return '', {}

    projection_by_target = build_unique_projection_map_by_target(source_sql)
    seen = set()
    matches = []
    for rank, candidate in build_source_select_candidates(source_sql, dimension_table):
        for variant in build_source_select_variants_for_projected_expression(
            source_sql,
            candidate,
            '',
            projection_by_target=projection_by_target,
            allow_temp_source_inlining=True,
        ):
            variant = strip_increment_placeholder_conditions(variant)
            normalized = canonicalize_source_select_for_match(variant)
            if not normalized or normalized in seen:
                continue
            seen.add(normalized)
            if select_uses_temp_sources(variant):
                continue
            if HDW_DIM_TABLE_REF_PATTERN.search(mask_sql_string_literals(variant)):
                continue
            expression_map = extract_select_expression_map_from_select(variant)
            expression_map = qualify_single_source_unqualified_projection_fields(expression_map, variant)
            if missing_projection_fields(expression_map, required_fields):
                continue
            matches.append((rank, variant, expression_map))

    if not matches:
        return '', {}
    # 对 DIM 表优先选已经落到真实 HDW 表的 SELECT，即使它不是最终 INSERT。
    matches.sort(key=lambda item: (item[0] if item[0] != 5 else 1, item[0]))
    _rank, select_sql, expression_map = matches[0]
    return select_sql, expression_map


def build_dimension_hdw_source_derived_select(dimension_table, source_sql, required_fields):
    """把 DIM 抽取逻辑改写成输出同名字段的真实 HDW 来源派生 SELECT。"""
    source_select, expression_map = find_dimension_hdw_source_select_for_fields(
        source_sql,
        dimension_table,
        required_fields,
    )
    if not source_select:
        return ''
    derived_select = render_select_with_required_fields(source_select, expression_map, required_fields)
    if not derived_select:
        return ''
    return strip_sql_statement_semicolon(
        strip_increment_placeholder_conditions(derived_select)
    )


def rewrite_projected_dimension_joins_to_hdw_sources(select_sql, projected_expression, extract_logic):
    """把指标实际引用的 DIM_* JOIN 替换为其真实 HDW 来源派生表。"""
    if not select_sql or not projected_expression or not extract_logic:
        return select_sql
    span = find_select_clause_span(select_sql)
    if not span:
        return select_sql
    join_spans = iter_top_level_join_spans(select_sql, span[1])
    if not join_spans:
        return select_sql

    expression_qualifiers = set(extract_expression_qualifiers(projected_expression))
    pieces = []
    last = 0
    changed = False
    for start, end in join_spans:
        join_sql = select_sql[start:end]
        parsed = parse_simple_dimension_table_join(join_sql)
        replacement = ''
        if parsed and parsed['alias'] in expression_qualifiers:
            mapping = extract_logic.get(parsed['table'], {})
            source_sql = mapping.get('source_sql', '')
            required_fields = dimension_join_required_fields(
                parsed['alias'],
                projected_expression,
                join_sql,
            )
            derived_select = build_dimension_hdw_source_derived_select(
                parsed['table'],
                source_sql,
                required_fields,
            )
            if derived_select:
                replacement = (
                    f"{parsed['leading']}{parsed['join_type']} (\n"
                    f"{derived_select}\n"
                    f") {parsed['alias']}{parsed['rest']}"
                )
        if replacement:
            pieces.append(select_sql[last:start])
            pieces.append(replacement)
            last = end
            changed = True

    if not changed:
        return select_sql
    pieces.append(select_sql[last:])
    return ''.join(pieces)


def projected_expression_uses_only_unfiltered_ignorable_dimension(select_sql, expression):
    """识别只服务未过滤受控 DIM 维表的投影表达式。"""
    if not select_sql or not expression:
        return False
    span = find_select_clause_span(select_sql)
    if not span:
        return False
    alias_to_table, _table_to_alias = extract_table_alias_map(select_sql)
    expression_qualifiers = set(extract_expression_qualifiers(expression))
    if not expression_qualifiers:
        return False

    expression_tables = {
        alias_to_table.get(qualifier, qualifier).upper()
        for qualifier in expression_qualifiers
    }
    if not expression_tables.issubset(IGNORABLE_DIMENSION_JOIN_TABLES_WITHOUT_FILTERS):
        return False

    where_qualifiers = set(top_level_where_qualifiers(select_sql, span[1]))
    for table in expression_tables:
        table_aliases = {
            alias
            for alias, alias_table in alias_to_table.items()
            if alias_table.upper() == table
        }
        if where_qualifiers & (table_aliases | {table}):
            return False
    return True


def drop_unused_left_joins_for_select_outputs(select_sql):
    """删除未参与当前 SELECT 输出列的顶层 LEFT JOIN，用于内联临时表派生查询。"""
    select_clause = extract_select_clause(select_sql)
    if not select_clause:
        return select_sql
    if re.search(r'(^|,)\s*(?:[A-Z_][A-Z0-9_]*\.)?\*', select_clause, re.IGNORECASE):
        return select_sql
    return drop_unused_left_joins_for_projected_expression(select_sql, select_clause)


def resolve_temp_key_source_select(source_sql, select_sql, projected_expression=None):
    """把可证明的 TMP 主键表 JOIN 消解为真实 HDW 来源 SELECT。

    仅处理形如 FROM TMP.key TMP INNER JOIN @HDW_SCHEMA.real Q ON Q.key = TMP.key
    的数据临时表 SELECT。TMP 表必须在同一 source_sql 中有 CREATE/INSERT 定义，且
    INNER JOIN 的 ON 条件必须全部是 TMP 与真实表之间的等值键条件。
    """
    temp_aliases = extract_temp_source_aliases(select_sql)
    if not temp_aliases:
        return ''

    temp_sources_by_alias = {item['alias']: item for item in temp_aliases}

    table_ref = r'(?:@?[A-Z_][A-Z0-9_]*\.)?[A-Z_][A-Z0-9_]*'
    def optional_alias_pattern(group_name):
        return (
            r'(?:\s+(?:AS\s+)?'
            r'(?!(?:ON|WHERE|JOIN|LEFT|RIGHT|INNER|FULL|GROUP|ORDER)\b)'
            rf'(?P<{group_name}>[A-Z_][A-Z0-9_]*))?'
        )

    pattern = re.compile(
        r'\bFROM\s+(?P<temp_ref>' + table_ref + r')'
        + optional_alias_pattern('temp_alias') +
        r'\s+(?P<join_type>INNER\s+JOIN|JOIN)\s+(?P<anchor_ref>' + table_ref + r')'
        + optional_alias_pattern('anchor_alias') +
        r'\s+ON\s+',
        re.IGNORECASE,
    )
    match = pattern.search(select_sql)
    if not match:
        return ''

    matched_temp_alias = (match.group('temp_alias') or alias_from_table_ref(match.group('temp_ref'))).upper()
    temp_source = temp_sources_by_alias.get(matched_temp_alias)
    if not temp_source:
        return ''
    if not source_sql_defines_table(source_sql, temp_source['table']):
        return ''

    anchor_ref = match.group('anchor_ref')
    anchor_alias = (match.group('anchor_alias') or alias_from_table_ref(anchor_ref)).upper()
    on_start = match.end()
    on_end = find_top_level_keyword(
        select_sql,
        on_start,
        (
            r'\bLEFT\s+JOIN\b',
            r'\bRIGHT\s+JOIN\b',
            r'\bINNER\s+JOIN\b',
            r'\bFULL\s+JOIN\b',
            r'\bJOIN\b',
            r'\bWHERE\b',
            r'\bGROUP\s+BY\b',
            r'\bHAVING\b',
            r'\bORDER\s+BY\b',
            r';',
        ),
    )
    if on_end == -1:
        on_end = len(select_sql)

    replacements, anchor_filters = build_temp_anchor_join_resolution(
        select_sql[on_start:on_end],
        matched_temp_alias,
        anchor_alias,
    )
    if not replacements:
        return ''
    replacements = add_same_name_temp_anchor_replacements(
        select_sql[on_end:],
        matched_temp_alias,
        anchor_alias,
        replacements,
    )

    rewritten = (
        select_sql[:match.start()]
        + f"FROM {anchor_ref} {anchor_alias}"
        + "\n"
        + select_sql[on_end:].lstrip()
    )
    rewritten = replace_qualified_refs(rewritten, replacements)
    required_aliases = set(extract_expression_qualifiers(projected_expression or ''))
    required_aliases.add(anchor_alias)
    rewritten = drop_unused_temp_joins(rewritten, required_aliases)
    for condition in anchor_filters:
        rewritten = append_sql_filter_condition(rewritten, replace_qualified_refs(condition, replacements))
    return rewritten


def candidate_rank_for_projection_target(projection_target, final_target):
    """为 source_sql 中的 SELECT 候选排序，优先选择数据临时表来源。"""
    projection_target = (projection_target or '').upper()
    final_target = (final_target or '').upper()
    if projection_target == final_target:
        return 0
    if projection_target.startswith(('TMP_HDW_', 'TMP_KEY_')):
        return 4
    if projection_target.startswith(('TEMP_', 'TMP_')):
        return 1
    return 2


def build_source_select_candidates(source_sql, target_table):
    """构建带优先级的 SELECT 候选。"""
    candidates = []
    target_select = extract_select_from_insert_target(source_sql, target_table)
    if target_select:
        candidates.append((0, target_select))

    for projection in extract_insert_projection_maps(source_sql):
        select_sql = projection.get('select_sql', '')
        if not select_sql:
            continue
        rank = candidate_rank_for_projection_target(projection.get('target_table'), target_table)
        candidates.append((rank, select_sql))

    candidates.extend((5, candidate) for candidate in iter_select_statements(source_sql))

    unique_candidates = []
    seen = set()
    for rank, candidate in candidates:
        normalized = candidate.strip()
        if not normalized or normalized in seen:
            continue
        seen.add(normalized)
        unique_candidates.append((rank, candidate))
    return unique_candidates


def extract_qualified_field_refs(expression):
    """提取表达式中的 table.field 引用。"""
    return ordered_unique_upper(
        f'{qualifier}.{field}'
        for qualifier, field in re.findall(
            r'\b([A-Z_][A-Z0-9_]*)\.([A-Z_][A-Z0-9_]*)\b',
            expression or '',
            re.IGNORECASE,
        )
    )


def select_supports_projected_expression(select_sql, projected_expression):
    """判断候选 SELECT 是否包含投影表达式需要的来源字段。"""
    refs = extract_qualified_field_refs(projected_expression)
    if not refs:
        return True

    _alias_to_table, table_to_alias = extract_table_alias_map(select_sql)
    normalized_select = normalize_expression_aliases(select_sql, table_to_alias).upper()
    if all(ref in normalized_select for ref in refs):
        return True

    raw_select = (select_sql or '').upper()
    top_alias_to_table, _top_table_to_alias = extract_top_level_table_alias_map(select_sql)
    derived_inner_select, derived_alias = extract_top_level_derived_from_select(select_sql)
    derived_output_fields = set(extract_select_expression_map_from_select(derived_inner_select).keys()) if derived_inner_select else set()
    for ref in refs:
        if ref in normalized_select or ref in raw_select:
            continue
        qualifier, field = ref.split('.', 1)
        if qualifier == derived_alias and field in derived_output_fields:
            continue
        table = top_alias_to_table.get(qualifier, qualifier)
        aliases = [
            alias
            for alias, source_table in top_alias_to_table.items()
            if source_table == table
        ]
        matches = {
            alias
            for alias in aliases
            if f'{alias}.{field}' in raw_select or f'{alias}.{field}' in normalized_select
        }
        if len(matches) != 1:
            return False
    return True


def canonicalize_source_select_for_match(select_sql):
    """候选 SELECT 去重用的规范化文本，不改变实际输出 SQL。"""
    normalized = strip_sql_line_comments(select_sql or '').strip().rstrip(';').strip()
    return re.sub(r'\s+', ' ', normalized).upper()


def is_single_constant_sum_expression(expression):
    """判断表达式是否为 SUM(常量)，这类行数度量可沿最终目标链路选源。"""
    text = strip_balanced_outer_parentheses((expression or '').strip())
    return bool(re.fullmatch(r'SUM\s*\(\s*-?\d+(?:\.\d+)?\s*\)', text, re.IGNORECASE))


def build_source_select_variants_for_projected_expression(
    source_sql,
    candidate,
    projected_expression,
    projection_by_target=None,
    allow_temp_source_inlining=False,
):
    """构建候选 SELECT 的可证明变体，包括临时键消解和唯一临时表内联。"""
    variants = []
    if not candidate:
        return variants

    variants.append(candidate)
    resolved_candidate = resolve_temp_key_source_select(source_sql, candidate, projected_expression)
    if resolved_candidate:
        variants.append(resolved_candidate)

    if allow_temp_source_inlining and select_uses_temp_sources(candidate) and (
        not resolved_candidate or select_uses_temp_sources(resolved_candidate)
    ):
        projection_by_target = projection_by_target or build_unique_projection_map_by_target(source_sql)
        inlined_candidate = inline_temp_sources_as_derived_tables(
            source_sql,
            candidate,
            projection_by_target=projection_by_target,
        )
        if inlined_candidate:
            variants.append(inlined_candidate)
        else:
            latest_projection_by_target = build_latest_projection_map_by_target(source_sql)
            latest_inlined_candidate = inline_temp_sources_as_derived_tables(
                source_sql,
                candidate,
                projection_by_target=latest_projection_by_target,
            )
            if latest_inlined_candidate:
                variants.append(latest_inlined_candidate)
    return variants


def find_source_select_for_projected_expression(
    source_sql,
    target_table,
    projected_expression,
    allow_temp_source_inlining=False,
    allow_relaxed_ambiguous_candidate=False,
):
    """为已投影表达式选择来源 SELECT；默认无法唯一确定则返回空。"""
    candidates = build_source_select_candidates(source_sql, target_table)
    projection_by_target = build_unique_projection_map_by_target(source_sql)
    matches = []
    seen = set()
    for rank, candidate in candidates:
        for variant in build_source_select_variants_for_projected_expression(
            source_sql,
            candidate,
            projected_expression,
            projection_by_target=projection_by_target,
            allow_temp_source_inlining=allow_temp_source_inlining,
        ):
            variant = strip_increment_placeholder_conditions(variant)
            normalized = canonicalize_source_select_for_match(variant)
            if not normalized or normalized in seen:
                continue
            seen.add(normalized)
            if select_uses_temp_sources(variant):
                continue
            if not projected_expression_visible_in_top_level_scope(variant, projected_expression):
                continue
            if not select_supports_projected_expression(variant, projected_expression):
                continue
            matches.append((rank, variant))

    if not matches:
        return ''
    best_rank = min(rank for rank, _candidate in matches)
    best_matches = [candidate for rank, candidate in matches if rank == best_rank]
    if len(best_matches) == 1:
        return best_matches[0]

    if (
        not extract_qualified_field_refs(projected_expression)
        and best_rank == 0
        and is_single_constant_sum_expression(projected_expression)
    ):
        return best_matches[0]

    primary_sources = [
        extract_source_table_from_select(candidate)
        for candidate in best_matches
    ]
    non_empty_primary_sources = [source for source in primary_sources if source]
    if (
        non_empty_primary_sources
        and len(set(non_empty_primary_sources)) == 1
    ):
        return best_matches[-1]
    if allow_relaxed_ambiguous_candidate:
        for candidate in best_matches:
            if extract_schema_aware_ods_table_refs(candidate):
                return candidate
        return best_matches[0]
    return ''


def find_direct_source_select_for_projected_expression(source_sql, target_table, projected_expression):
    """旧 DF 来源中优先选择无临时表的直接 SELECT，必要时把临时来源内联为派生表。"""
    if not source_sql or not target_table or not projected_expression:
        return ''
    if not extract_expression_qualifiers(projected_expression):
        return ''

    projection_by_target = build_unique_projection_map_by_target(source_sql)
    matches = []
    seen = set()
    for rank, candidate in build_source_select_candidates(source_sql, target_table):
        variants = []
        if candidate and not select_uses_temp_sources(candidate):
            variants.append(candidate)
        if candidate and select_uses_temp_sources(candidate) and first_source_is_temp_table(candidate):
            inlined_candidate = inline_temp_sources_as_derived_tables(
                source_sql,
                candidate,
                projection_by_target=projection_by_target,
            )
            if inlined_candidate:
                variants.append(inlined_candidate)

        for variant in variants:
            variant = strip_increment_placeholder_conditions(variant)
            variant = strip_upsert_target_not_exists_filter(variant, source_sql, target_table)
            variant = drop_unused_left_joins_for_projected_expression(variant, projected_expression)
            normalized = canonicalize_source_select_for_match(variant)
            if not normalized or normalized in seen:
                continue
            seen.add(normalized)
            if select_uses_temp_sources(variant):
                continue
            if not projected_expression_visible_in_top_level_scope(variant, projected_expression):
                continue
            if not select_supports_projected_expression(variant, projected_expression):
                continue
            if not extract_schema_aware_ods_table_refs(variant):
                continue
            matches.append((rank, variant))

    if not matches:
        return ''
    best_rank = min(rank for rank, _candidate in matches)
    best_matches = [candidate for rank, candidate in matches if rank == best_rank]
    return best_matches[0] if len(best_matches) == 1 else ''


def strip_sql_statement_semicolon(sql_text):
    """移除单条 SQL 末尾分号，便于嵌入 CTE。"""
    sql_text = (sql_text or '').strip().rstrip(';').strip()
    return strip_empty_where_boolean_groups(sql_text)


def normalize_clause_keyword_spacing(sql_text):
    """修复条件裁剪后子句关键字与前一个表达式粘连的问题。"""
    if not sql_text:
        return sql_text
    return re.sub(
        r'(?i)(?<=[A-Z0-9_)\]\'"])(?=(?:GROUP\s+BY|HAVING|ORDER\s+BY|LIMIT|UNION(?:\s+ALL)?)\b)',
        ' ',
        sql_text,
    )


def strip_empty_where_boolean_groups(sql_text):
    """删除无条件内容的 WHERE/AND/OR 空括号分组。"""
    if not sql_text:
        return ''
    result = re.sub(
        r'\s+\b(AND|OR)\b\s*\(\s*\)',
        '',
        sql_text,
        flags=re.IGNORECASE | re.DOTALL,
    )
    result = re.sub(
        r'(?im)^([ \t]*)\bWHERE\b\s*\(\s*\)\s*(?:AND|OR)\b\s+',
        r'\1WHERE ',
        result,
        flags=re.IGNORECASE | re.DOTALL,
    )
    result = re.sub(
        r'\s+\bWHERE\b\s*\(\s*\)\s*(?=(?:GROUP\s+BY|HAVING|ORDER\s+BY|LIMIT|UNION|;|$|\)))',
        '',
        result,
        flags=re.IGNORECASE | re.DOTALL,
    )
    return normalize_clause_keyword_spacing(result.strip())


def temp_source_tables_from_select(select_sql):
    """按出现顺序提取 SELECT 引用的临时表名。"""
    return ordered_unique_upper(item['table'] for item in extract_temp_source_aliases(select_sql))


def replace_temp_table_refs_with_cte_names(sql_text):
    """把 tmp.xxx/temp.xxx 引用改写为同名 CTE 引用。"""
    if not sql_text:
        return ''
    return re.sub(
        r'\b(?:TMP|TEMP)\.([A-Z_][A-Z0-9_]*)\b',
        lambda match: match.group(1).upper(),
        sql_text,
        flags=re.IGNORECASE,
    )


def select_references_schema_table(select_sql, schema_name, table_name):
    """判断 SELECT 的 FROM/JOIN 是否直接引用了指定 schema.table。"""
    schema_name = normalize_sql_identifier(schema_name)
    table_name = normalize_sql_identifier(table_name)
    if not select_sql or not schema_name or not table_name:
        return False
    pattern = (
        r'\b(?:FROM|JOIN)\s+'
        rf'[`"]?{re.escape(schema_name)}[`"]?\s*\.\s*'
        rf'[`"]?{re.escape(table_name)}[`"]?(?![A-Z0-9_])'
    )
    return bool(re.search(pattern, select_sql, re.IGNORECASE))


def replace_schema_table_refs_with_cte_names(sql_text, table_names):
    """把可追溯的 schema.table 来源改写为同名 CTE，保留原有别名。"""
    if not sql_text:
        return ''
    result = sql_text
    for table_name in sorted(ordered_unique_upper(table_names or []), key=len, reverse=True):
        pattern = (
            r'\b(FROM|JOIN)\s+'
            r'(?:@?[`"]?[A-Z_][A-Z0-9_]*[`"]?\s*\.\s*)'
            rf'[`"]?{re.escape(table_name)}[`"]?(?![A-Z0-9_])'
        )
        result = re.sub(
            pattern,
            lambda match: f"{match.group(1).upper()} {table_name}",
            result,
            flags=re.IGNORECASE,
        )
    return result


def is_public_datafactory_intermediate_table(table_name):
    """只对 public 下的质控中间表尝试递归展开，避免字典/组织等普通 public 表误触发。"""
    table_name = normalize_sql_identifier(table_name)
    return bool(table_name and 'QCTAG' in table_name)


def residual_public_qctag_tables(sql_text):
    """返回 SQL 中仍直接读取的 public.*QCTAG* 表。"""
    return ordered_unique_upper(
        table
        for table in re.findall(
            r'\b(?:FROM|JOIN)\s+public\.([A-Z0-9_]*QCTAG_[A-Z0-9_]*)\b',
            sql_text or '',
            re.IGNORECASE,
        )
    )


def ensure_residual_public_qctag_refs_are_not_wn_intermediate(
    sql_text,
    datafactory_source_map=None,
    refresh_context=None,
):
    """残留 public QCTAG 若实际来自 WN_* 中间库，按中间库模式跳过 ODS。"""
    current_map = datafactory_source_map
    for table_name in residual_public_qctag_tables(sql_text):
        _datafactory_table, dependency_source_sql, current_map = resolve_datafactory_source_sql_for_hdw_table(
            table_name,
            datafactory_source_map=current_map,
            force_refresh=False,
            refresh_context=refresh_context,
        )
        if source_sql_reads_wn_intermediate_table(dependency_source_sql):
            print(
                f"  ℹ️  public 中间表 {table_name} 的旧 DataFactory source_sql "
                "直接读取 WN_ 中间库来源，ODS 层 SQL 不生成"
            )
            raise LayerGenerationSkip('ODS', INTERMEDIATE_LIBRARY_ODS_SKIP_STATUS)
    return current_map


def skip_untraceable_residual_public_qctag_ods(sql_text, datafactory_source_map=None):
    """最终 ODS SQL 仍读取 public QCTAG 且缺少可展开的 DF source_sql 时，按不可追溯跳过。"""
    residual_tables = residual_public_qctag_tables(sql_text)
    if not residual_tables:
        return

    source_map = datafactory_source_map or {}
    untraceable_tables = [
        table_name
        for table_name in residual_tables
        if not str(source_map.get(table_name) or '').strip()
    ]
    if not untraceable_tables:
        return

    table_list = '、'.join(untraceable_tables)
    print(
        f"  ℹ️ ODS 查询仍依赖 public HDW 质控结果表，"
        f"但未找到可继续展开的 DataFactory source_sql：{table_list}"
    )
    raise LayerGenerationSkip(
        'ODS',
        f"{UNTRACEABLE_PUBLIC_QCTAG_ODS_SKIP_STATUS}：{table_list}",
    )


def build_unique_projection_map_by_target(source_sql):
    """构建 target_table -> projection map；同一目标多段不同写入视为不可唯一证明。"""
    grouped = defaultdict(list)
    for projection in extract_insert_projection_maps(source_sql):
        grouped[projection['target_table']].append(projection)

    result = {}
    for target_table, projections in grouped.items():
        unique = []
        seen = set()
        for projection in projections:
            key = projection.get('select_sql', '').strip()
            if key in seen:
                continue
            seen.add(key)
            unique.append(projection)
        if len(unique) == 1:
            result[target_table] = unique[0]
        else:
            result[target_table] = None
    return result


def resolve_unique_target_projection_expressions(source_sql, target_table, required_fields):
    """沿唯一 DF 落表投影追溯字段；遇到多写、缺列或循环时拒绝返回半成品。"""
    projection_by_target = build_unique_projection_map_by_target(source_sql)
    target_candidates = datafactory_target_table_aliases(target_table)
    root_table = next(
        (
            normalize_sql_identifier(candidate)
            for candidate in target_candidates
            if projection_by_target.get(normalize_sql_identifier(candidate))
        ),
        '',
    )
    if not root_table:
        return {}

    def resolve_field(table_name, field_name, visiting):
        table_name = normalize_sql_identifier(table_name)
        field_name = normalize_sql_identifier(field_name)
        visit_key = (table_name, field_name)
        if not table_name or not field_name or visit_key in visiting:
            return ''

        projection = projection_by_target.get(table_name)
        if not projection:
            return ''
        expression = str((projection.get('expression_map') or {}).get(field_name) or '').strip()
        if not expression:
            return ''

        field_ref = parse_simple_field_reference(expression)
        if not field_ref:
            return expression

        qualifier, source_field = field_ref
        alias_to_table, _table_to_alias = extract_table_alias_map(projection.get('select_sql', ''))
        source_table = alias_to_table.get(qualifier, qualifier) if qualifier else ''
        if not source_table:
            source_tables = ordered_unique_upper(
                normalize_sql_identifier(table)
                for table in select_source_tables(projection.get('select_sql', ''))
                if normalize_sql_identifier(table) in projection_by_target
            )
            if len(source_tables) == 1:
                source_table = source_tables[0]
        source_table = normalize_sql_identifier(source_table)
        if not source_table or source_table not in projection_by_target:
            return expression

        resolved = resolve_field(source_table, source_field, visiting | {visit_key})
        return resolved or ''

    resolved = {}
    for field in ordered_unique_upper(required_fields or []):
        expression = resolve_field(root_table, field, set())
        if not expression:
            return {}
        resolved[field] = expression
    return resolved


def build_latest_projection_map_by_target(source_sql):
    """构建 target_table -> 最新 projection map，用于旧脚本多版本片段的临时表链路内联。"""
    result = {}
    for projection in extract_insert_projection_maps(source_sql):
        target_table = projection.get('target_table', '').upper()
        if target_table:
            result[target_table] = projection
    return result


def collect_temp_cte_projection_chain(source_sql, root_select_sql, projection_by_target=None):
    """收集 root SELECT 依赖的临时表定义，按 CTE 可执行顺序返回。"""
    projection_by_target = projection_by_target or build_unique_projection_map_by_target(source_sql)
    ordered = []
    visited = set()
    visiting = set()

    def visit(table_name):
        table_name = (table_name or '').upper()
        if not table_name or table_name in visited:
            return True
        if table_name in visiting:
            return False
        projection = projection_by_target.get(table_name)
        if projection is None:
            # 同一表名同时存在 TMP 装配和 PUBLIC 落表时，按“不自引用”的投影选 TMP 装配。
            raw = [
                p for p in extract_insert_projection_maps(source_sql)
                if p.get('target_table') == table_name
            ]
            candidates = [
                p for p in raw
                if table_name not in {
                    dep.upper() for dep in temp_source_tables_from_select(p.get('select_sql', ''))
                }
            ]
            if len(candidates) == 1:
                projection = candidates[0]
        if not projection:
            return False

        visiting.add(table_name)
        for dependency in temp_source_tables_from_select(projection.get('select_sql', '')):
            if not visit(dependency):
                return False
        visiting.remove(table_name)
        visited.add(table_name)
        ordered.append(projection)
        return True

    for temp_table in temp_source_tables_from_select(root_select_sql):
        if not visit(temp_table):
            return []
    return ordered


def normalize_sql_table_identifier(table_name):
    """提取无 schema 的 SQL 表名标识符。"""
    table_name = normalize_sql_identifier(table_name)
    if '.' in table_name:
        table_name = table_name.split('.')[-1].strip('"`')
    return table_name


def sql_table_reference_pattern(table_name):
    """生成兼容可选 schema/引号的表引用正则。"""
    table_name = normalize_sql_table_identifier(table_name)
    if not table_name:
        return r'(?!x)x'
    identifier_pattern = r'[`"]?[A-Z_][A-Z0-9_]*[`"]?'
    return (
        rf'(?:@?{identifier_pattern}\s*\.\s*)?'
        rf'[`"]?{re.escape(table_name)}[`"]?(?![A-Z0-9_])'
    )


def source_sql_updates_target(source_sql, target_table):
    """判断 DF 脚本是否对同一目标表存在 UPDATE，标识 upsert 场景。"""
    if not source_sql or not target_table:
        return False
    pattern = (
        r'\bUPDATE\s+(?:ONLY\s+)?'
        + sql_table_reference_pattern(target_table)
        + r'(?:\s+(?:AS\s+)?[A-Z_][A-Z0-9_]*)?(?=\s|;|$)'
    )
    return bool(re.search(pattern, source_sql, re.IGNORECASE))


def condition_is_target_not_exists_filter(condition, target_table):
    """识别 INSERT 分支中用于目标表去重的 NOT EXISTS 条件。"""
    condition = strip_balanced_outer_parentheses((condition or '').strip())
    if not condition or not re.match(r'^NOT\s+EXISTS\s*\(', condition, re.IGNORECASE):
        return False
    target_ref_pattern = sql_table_reference_pattern(target_table)
    return bool(
        re.search(rf'\b(?:FROM|JOIN)\s+{target_ref_pattern}', condition, re.IGNORECASE)
    )


def strip_upsert_target_not_exists_filter(select_sql, source_sql, target_table):
    """旧 DF upsert 中移除 INSERT 去重反查，避免误作为 ODS 数据过滤。"""
    if not select_sql:
        return select_sql
    return strip_top_level_where_conditions(
        select_sql,
        lambda condition: condition_is_target_not_exists_filter(condition, target_table),
    )


def build_temp_cte_source_select(source_sql, target_table):
    """把旧 DataFactory 临时表链路内联为 WITH CTE + 最终 SELECT。"""
    target_select = extract_select_from_insert_target(source_sql, target_table)
    if not target_select or not select_uses_temp_sources(target_select):
        return ''

    projections = collect_temp_cte_projection_chain(source_sql, target_select)
    if not projections:
        return ''

    cte_parts = []
    for projection in projections:
        cte_select = strip_sql_statement_semicolon(
            strip_increment_placeholder_conditions(
                replace_temp_table_refs_with_cte_names(projection.get('select_sql', ''))
            )
        )
        if not cte_select:
            return ''
        cte_parts.append(f"{projection['target_table']} AS (\n{cte_select}\n)")

    final_select = strip_sql_statement_semicolon(
        strip_increment_placeholder_conditions(
            replace_temp_table_refs_with_cte_names(target_select)
        )
    )
    final_select = strip_upsert_target_not_exists_filter(final_select, source_sql, target_table)
    if not final_select:
        return ''
    result_sql = "WITH " + ",\n".join(cte_parts) + "\n" + final_select
    ensure_residual_public_qctag_refs_are_not_wn_intermediate(result_sql)
    return result_sql


def build_final_projection_cte_source_select(source_sql, target_table):
    """把普通 HDW source_sql 包成最终字段 CTE，保留 HDW 输出字段别名。"""
    target_table = normalize_sql_identifier(target_table)
    target_select = extract_select_from_insert_target(source_sql, target_table)
    if not target_select or select_uses_temp_sources(target_select):
        return ''

    final_cte_name = f"TMP_{target_table}_FINAL"
    target_select = strip_sql_statement_semicolon(
        strip_increment_placeholder_conditions(target_select)
    )
    if not target_select:
        return ''
    return (
        f"WITH {final_cte_name} AS (\n"
        f"{target_select}\n"
        ")\n"
        "SELECT *\n"
        f"FROM {final_cte_name} {final_cte_name}"
    )


def extract_top_level_derived_star_temp_alias_map(select_sql):
    """识别 FROM (SELECT * FROM TMP.xxx ...) alias 这种派生别名到临时表的映射。"""
    result = {}
    span = find_select_clause_span(select_sql)
    if not span:
        return result
    from_start = find_top_level_keyword(select_sql, span[1], (r'\bFROM\b',))
    if from_start == -1:
        return result
    derived_start = skip_sql_gap(select_sql, from_start + len('FROM'))
    if derived_start >= len(select_sql) or select_sql[derived_start] != '(':
        return result
    derived_end = find_matching_parenthesis(select_sql, derived_start)
    if derived_end == -1:
        return result
    alias_match = re.match(
        r'\s*(?:AS\s+)?([A-Z_][A-Z0-9_]*)\b',
        select_sql[derived_end + 1:],
        re.IGNORECASE,
    )
    if not alias_match:
        return result

    inner_select = select_sql[derived_start + 1:derived_end].strip()
    select_clause = extract_select_clause(inner_select)
    if not select_clause:
        return result
    _modifier, select_items_sql = split_select_modifier_prefix(select_clause)
    if not re.search(r'(^|,)\s*(?:[A-Z_][A-Z0-9_]*\.)?\*\s*(?:,|$)', select_items_sql, re.IGNORECASE):
        return result

    source_table = extract_source_table_from_select(inner_select)
    if source_table and is_temp_table_ref('', source_table):
        result[alias_match.group(1).upper()] = source_table.upper()
    return result


def projected_expression_uses_renamed_output_field(source_sql, target_table, projected_expression):
    """判断投影表达式是否依赖 source_sql 中被改名输出的简单字段。"""
    if not source_sql or not target_table or not projected_expression:
        return False
    target_select = extract_select_from_insert_target(source_sql, target_table)
    if not target_select:
        return False
    _alias_to_table, table_to_alias = extract_table_alias_map(target_select)
    expression_map = extract_select_expression_map(source_sql, target_table)
    source_expression_map = qualify_single_source_unqualified_projection_fields(
        expression_map,
        target_select,
    )
    normalized_projected = normalize_expression_aliases(projected_expression, table_to_alias)
    candidates = ordered_unique([projected_expression, normalized_projected])
    for output_field, source_expr in source_expression_map.items():
        field_ref = parse_simple_field_reference(source_expr)
        if not field_ref:
            continue
        _qualifier, source_field = field_ref
        if source_field == output_field.upper():
            continue
        variants = ordered_unique(
            strip_balanced_outer_parentheses(variant)
            for variant in (
                source_expr,
                normalize_expression_aliases(source_expr, table_to_alias),
            )
            if variant
        )
        for variant in variants:
            variant_pattern = rf'(?<![A-Z0-9_]){re.escape(variant)}(?![A-Z0-9_])'
            if any(re.search(variant_pattern, candidate, re.IGNORECASE) for candidate in candidates):
                return True
    return False


def build_pruned_temp_cte_source_select(
    source_sql,
    target_table,
    required_fields,
    datafactory_source_map=None,
    force_refresh_datafactory_dependencies=False,
    refresh_context=None,
):
    """按最终输出字段反向追溯旧 DF 临时表链路，只保留可计算所需字段。"""
    required_fields = ordered_unique_upper(required_fields or [])
    if not required_fields:
        return build_temp_cte_source_select(source_sql, target_table)

    target_select = extract_select_from_insert_target(source_sql, target_table)
    if not target_select or not select_uses_temp_sources(target_select):
        return ''

    all_projections = extract_insert_projection_maps(source_sql)
    projections_by_target = defaultdict(list)
    for projection in all_projections:
        projection_target = (projection.get('target_table') or '').upper()
        if projection_target:
            projections_by_target[projection_target].append(projection)

    def projection_start_index(projection):
        return int(projection.get('_start_index') or 0)

    def projection_replaces_target(projection):
        return projection.get('_projection_kind') in {'create_select', 'create_as'}

    def effective_projection_group(table_name, cutoff_index=None):
        table_name = (table_name or '').upper()
        candidates = [
            projection
            for projection in projections_by_target.get(table_name, [])
            if cutoff_index is None or projection_start_index(projection) < cutoff_index
        ]
        if not candidates:
            return []
        last_replacement_index = -1
        for index, projection in enumerate(candidates):
            if projection_replaces_target(projection):
                last_replacement_index = index
        if last_replacement_index >= 0:
            return candidates[last_replacement_index:]
        return candidates

    def collect_required_by_table_from_select(select_sql, ancestor_selects=None):
        """收集当前 SELECT 及其可判定派生来源所需的临时表字段。

        裁剪投影时不能只看最终输出列。`DISTINCT ON`、窗口表达式和
        `ORDER BY` 都可能引用一个不会出现在最终业务字段列表中的列；若
        来源是 `FROM (SELECT ... FROM TMP ...) alias`，该列仍必须沿 CTE
        投影闭包保留。多来源的裸字段没有唯一归属，保持不推断的保守策略。
        """
        # 个别旧 DF 脚本会把同一派生 SELECT 包在多层括号内；解析器在
        # 这种不规范结构下可能再次返回当前 SELECT。没有祖先保护会造成
        # 无限递归，尚未进入数据库就持续占用 CPU。
        select_key = str(select_sql or '').strip()
        ancestor_selects = set(ancestor_selects or ())
        if not select_key or select_key in ancestor_selects:
            return defaultdict(list)
        ancestor_selects.add(select_key)
        required_by_table = defaultdict(list)
        alias_to_table, _table_to_alias = extract_table_alias_map(select_sql)
        derived_temp_alias_map = extract_top_level_derived_star_temp_alias_map(select_sql)
        derived_inner_select, derived_alias, _derived_start, _derived_end = (
            extract_top_level_derived_from_select_span(select_sql)
        )
        alias_to_table.update(derived_temp_alias_map)
        expression_map = extract_select_expression_map_from_select(select_sql)
        derived_explicit_output_fields = set()
        if derived_inner_select and derived_alias and derived_alias.upper() in derived_temp_alias_map:
            # 对 `SELECT *, <表达式> AS RN`，外层 RN 不是底层临时表字段；
            # 其实际依赖会在递归扫描派生 SELECT 时收集。避免误要求
            # TMP.RN，同时仍让 `*` 中的外层业务字段按同名透传。
            derived_explicit_output_fields = set(
                extract_select_expression_map_from_select(derived_inner_select).keys()
            )
        for expression in expression_map.values():
            add_qualified_refs_to_required_tables(expression, alias_to_table, required_by_table)
        add_qualified_refs_to_required_tables(
            extract_select_modifier_prefix(select_sql),
            alias_to_table,
            required_by_table,
        )
        select_tail = select_clause_tail(select_sql)
        if derived_temp_alias_map or derived_alias:
            select_tail = mask_parenthesized_sql(select_tail)
        add_qualified_refs_to_required_tables(select_tail, alias_to_table, required_by_table)

        if derived_explicit_output_fields:
            derived_table = normalize_sql_identifier(derived_temp_alias_map.get(derived_alias.upper(), ''))
            if derived_table:
                required_by_table[derived_table] = [
                    field
                    for field in required_by_table.get(derived_table, [])
                    if field.upper() not in derived_explicit_output_fields
                ]

        # 派生 SELECT 自己的 DISTINCT ON / OVER / ORDER BY 语义不能因外层
        # 仅投影部分业务字段而丢失。递归结果仍按真实临时表名汇总，后续
        # render_table_cte 会把这些字段加入同一份 CTE 投影。
        if derived_inner_select:
            nested_required = collect_required_by_table_from_select(
                derived_inner_select, ancestor_selects
            )
            for table_name, fields in nested_required.items():
                required_by_table[table_name].extend(fields)

        temp_sources = extract_temp_source_aliases(select_sql)
        source_tables = {table for table in alias_to_table.values() if table}
        if not derived_temp_alias_map and len(temp_sources) == 1 and len(source_tables) == 1:
            temp_source = temp_sources[0]
            temp_table = normalize_sql_identifier(temp_source.get('table', ''))
            excluded_identifiers = {
                normalize_sql_identifier(temp_source.get('schema', '')),
                temp_table,
                normalize_sql_identifier(temp_source.get('alias', '')),
            }
            excluded_identifiers.update(alias_to_table.keys())
            if derived_alias:
                excluded_identifiers.add(derived_alias)
            # 修饰符包含 DISTINCT ON (...)；表达式包含窗口 PARTITION/ORDER；
            # tail 包含 ORDER BY。三者都属于可执行语义所需字段闭包。
            semantic_pieces = [
                extract_select_modifier_prefix(select_sql),
                *list(expression_map.values()),
                select_tail,
            ]
            for sql_piece in semantic_pieces:
                for field in extract_unqualified_field_identifiers(sql_piece):
                    if field and field not in excluded_identifiers:
                        required_by_table[temp_table].append(field)
        return required_by_table

    def extract_single_temp_star_source(select_sql):
        select_clause = extract_select_clause(select_sql)
        if not select_clause:
            return ''
        _modifier, select_items_sql = split_select_modifier_prefix(select_clause)
        select_items = [item.strip() for item in split_sql_csv(select_items_sql) if item.strip()]
        if len(select_items) != 1:
            return ''
        expression, _alias = split_expression_alias(select_items[0])
        if not re.fullmatch(r'(?:[A-Z_][A-Z0-9_]*\.)?\*', expression.strip(), re.IGNORECASE):
            return ''
        temp_sources = temp_source_tables_from_select(select_sql)
        if len(temp_sources) != 1:
            return ''
        return temp_sources[0]

    def target_projection_start_index():
        normalized_target_select = canonicalize_source_select_for_match(target_select)
        target_table_name = normalize_sql_identifier(target_table)
        for projection in reversed(projections_by_target.get(target_table_name, [])):
            if canonicalize_source_select_for_match(projection.get('select_sql', '')) == normalized_target_select:
                return projection_start_index(projection)
        return None

    target_columns = extract_insert_target_columns(source_sql, target_table)
    final_expression_map = extract_select_expression_map_from_select(target_select, target_columns)
    if missing_projection_fields(final_expression_map, required_fields):
        return ''

    final_select = render_select_with_required_fields(target_select, final_expression_map, required_fields)
    if not final_select:
        return ''
    final_select = drop_unused_left_joins_for_select_outputs(final_select)
    final_select = strip_sql_statement_semicolon(
        strip_increment_placeholder_conditions(
            replace_temp_table_refs_with_cte_names(final_select)
        )
    )
    final_select = strip_upsert_target_not_exists_filter(final_select, source_sql, target_table)
    if not final_select:
        return ''

    cte_bodies = {}
    cte_order = []
    rendered_requirements = {}
    visiting = set()
    def record_cte_body(cte_name, cte_body, projection_required_fields):
        cte_name = normalize_sql_identifier(cte_name)
        if cte_name not in cte_bodies:
            cte_order.append(cte_name)
        cte_bodies[cte_name] = f"{cte_name} AS (\n{cte_body}\n)"
        rendered_requirements[cte_name] = ordered_unique_upper(projection_required_fields or [])

    def render_datafactory_source_cte(table_name, projection_required_fields):
        """把 public 中间表通过旧 DataFactory source_sql 展开为同名 CTE。"""
        nonlocal datafactory_source_map
        table_name = normalize_datafactory_target_table_name(table_name)
        cte_name = normalize_sql_identifier(table_name)
        projection_required_fields = ordered_unique_upper(projection_required_fields or [])
        if not table_name or not cte_name or not projection_required_fields:
            return True
        if cte_name in projections_by_target:
            return False

        rendered_fields = rendered_requirements.get(cte_name)
        if rendered_fields is not None:
            if set(projection_required_fields).issubset(set(rendered_fields)):
                return True
            projection_required_fields = ordered_unique_upper(rendered_fields + projection_required_fields)

        dependency_candidates = datafactory_hdw_source_table_candidates(table_name)
        dependency_cached = bool(
            datafactory_source_map
            and any(datafactory_source_map.get(candidate) for candidate in dependency_candidates)
        )
        datafactory_table, dependency_source_sql, datafactory_source_map = resolve_datafactory_source_sql_for_hdw_table(
            table_name,
            datafactory_source_map=datafactory_source_map,
            force_refresh=force_refresh_datafactory_dependencies and not dependency_cached,
            refresh_context=refresh_context,
        )
        if not is_usable_source_sql(dependency_source_sql):
            return False
        if source_sql_reads_wn_intermediate_table(dependency_source_sql):
            print(
                f"  ℹ️  public 中间表 {table_name} 的旧 DataFactory source_sql "
                "直接读取 WN_ 中间库来源，ODS 层 SQL 不生成"
            )
            raise LayerGenerationSkip('ODS', INTERMEDIATE_LIBRARY_ODS_SKIP_STATUS)

        source_target_table = datafactory_table or table_name
        source_select = extract_select_from_insert_target(dependency_source_sql, source_target_table)
        target_columns = extract_insert_target_columns(dependency_source_sql, source_target_table)
        if not source_select:
            source_select = extract_select_from_source_sql(dependency_source_sql)
            target_columns = []
        if not source_select:
            return False
        expression_map = extract_select_expression_map_from_select(source_select, target_columns)
        expression_map = qualify_single_source_unqualified_projection_fields(expression_map, source_select)
        if missing_projection_fields(expression_map, projection_required_fields):
            return False

        cte_select = render_select_with_required_fields(
            source_select,
            expression_map,
            projection_required_fields,
        )
        if not cte_select:
            return False
        cte_select = drop_unused_left_joins_for_select_outputs(cte_select)
        cte_select = strip_sql_statement_semicolon(
            strip_increment_placeholder_conditions(
                replace_temp_table_refs_with_cte_names(cte_select)
            )
        )
        if not cte_select:
            return False
        record_cte_body(cte_name, cte_select, projection_required_fields)
        return True

    def render_table_cte(table_name, projection_required_fields, cutoff_index=None, cte_name=None):
        table_name = normalize_sql_identifier(table_name)
        cte_name = normalize_sql_identifier(cte_name or table_name)
        projection_required_fields = ordered_unique_upper(projection_required_fields or [])
        if not table_name or not cte_name or not projection_required_fields:
            return True

        rendered_fields = rendered_requirements.get(cte_name)
        if rendered_fields is not None:
            if set(projection_required_fields).issubset(set(rendered_fields)):
                return True
            projection_required_fields = ordered_unique_upper(rendered_fields + projection_required_fields)

        visit_key = (table_name, cutoff_index if cutoff_index is not None else -1, cte_name)
        if visit_key in visiting:
            return False

        projection_group = effective_projection_group(table_name, cutoff_index)
        if not projection_group:
            return False

        if len(projection_group) == 1 and not projection_group[0].get('expression_map'):
            star_source = extract_single_temp_star_source(projection_group[0].get('select_sql', ''))
            if star_source:
                visiting.add(visit_key)
                ok = render_table_cte(
                    star_source,
                    projection_required_fields,
                    projection_start_index(projection_group[0]),
                    cte_name=cte_name,
                )
                visiting.remove(visit_key)
                return ok
            return False

        visiting.add(visit_key)
        rendered_selects = []
        rendered_output_fields = []
        for projection in projection_group:
            target_columns = list(projection.get('expression_map', {}).keys())
            select_sql = projection.get('select_sql', '')
            expression_map = extract_select_expression_map_from_select(select_sql, target_columns)
            if missing_projection_fields(expression_map, projection_required_fields):
                visiting.remove(visit_key)
                return False
            preserve_union_select = (
                select_has_top_level_union(select_sql)
                and set(projection_required_fields) != set(target_columns)
            )
            if preserve_union_select:
                cte_select = select_sql
                projection_output_fields = target_columns or list(expression_map.keys())
            else:
                cte_select = render_select_with_required_fields(
                    select_sql,
                    expression_map,
                    projection_required_fields,
                )
                projection_output_fields = projection_required_fields
            if not cte_select:
                visiting.remove(visit_key)
                return False
            if not preserve_union_select:
                cte_select = drop_unused_left_joins_for_select_outputs(cte_select)
            cte_select = strip_sql_statement_semicolon(
                strip_increment_placeholder_conditions(cte_select)
            )
            if not cte_select:
                visiting.remove(visit_key)
                return False

            required_by_table = collect_required_by_table_from_select(cte_select)
            datafactory_dependency_tables = []
            for dependency_table, dependency_fields in required_by_table.items():
                dependency_table = normalize_sql_identifier(dependency_table)
                if dependency_table not in projections_by_target:
                    if (
                        is_public_datafactory_intermediate_table(dependency_table)
                        and select_references_schema_table(cte_select, 'PUBLIC', dependency_table)
                    ):
                        if not render_datafactory_source_cte(dependency_table, dependency_fields):
                            visiting.remove(visit_key)
                            return False
                        datafactory_dependency_tables.append(dependency_table)
                    continue
                if not render_table_cte(
                    dependency_table,
                    dependency_fields,
                    projection_start_index(projection),
                ):
                    visiting.remove(visit_key)
                    return False

            cte_select = strip_sql_statement_semicolon(
                replace_schema_table_refs_with_cte_names(
                    replace_temp_table_refs_with_cte_names(cte_select),
                    datafactory_dependency_tables,
                )
            )
            if not cte_select:
                visiting.remove(visit_key)
                return False
            rendered_selects.append(cte_select)
            rendered_output_fields.extend(projection_output_fields)

        visiting.remove(visit_key)
        if not rendered_selects:
            return False

        cte_body = "\nUNION ALL\n".join(rendered_selects)
        record_cte_body(cte_name, cte_body, rendered_output_fields or projection_required_fields)
        return True

    final_required_by_table = collect_required_by_table_from_select(final_select)
    final_cutoff_index = target_projection_start_index()
    final_datafactory_dependency_tables = []
    for dependency_table, dependency_fields in final_required_by_table.items():
        dependency_table = normalize_sql_identifier(dependency_table)
        if dependency_table not in projections_by_target:
            if (
                is_public_datafactory_intermediate_table(dependency_table)
                and select_references_schema_table(final_select, 'PUBLIC', dependency_table)
            ):
                if not render_datafactory_source_cte(dependency_table, dependency_fields):
                    return ''
                final_datafactory_dependency_tables.append(dependency_table)
            continue
        if not render_table_cte(dependency_table, dependency_fields, final_cutoff_index):
            return ''

    final_select = replace_schema_table_refs_with_cte_names(
        final_select,
        final_datafactory_dependency_tables,
    )

    if not cte_bodies:
        return ''

    def ordered_cte_bodies():
        cte_names = [name for name in cte_order if name in cte_bodies]
        cte_name_set = set(cte_names)
        ordered_names = []
        visited = set()
        visiting_names = set()

        def visit(name):
            if name in visited:
                return
            if name in visiting_names:
                return
            visiting_names.add(name)
            for dependency in select_source_tables(cte_bodies.get(name, '')):
                dependency = normalize_sql_identifier(dependency)
                if dependency in cte_name_set and dependency != name:
                    visit(dependency)
            visiting_names.remove(name)
            visited.add(name)
            ordered_names.append(name)

        for cte_name in cte_names:
            visit(cte_name)
        return [cte_bodies[cte_name] for cte_name in ordered_names]

    result_sql = "WITH " + ",\n".join(ordered_cte_bodies()) + "\n" + final_select
    datafactory_source_map = ensure_residual_public_qctag_refs_are_not_wn_intermediate(
        result_sql,
        datafactory_source_map=datafactory_source_map,
        refresh_context=refresh_context,
    )
    return result_sql


def find_temp_cte_source_select_for_projected_expression(source_sql, target_table, projected_expression, required_fields=None):
    """为旧 DF 临时表链路选择可执行 CTE SELECT；无法证明则返回空。"""
    source_select = ''
    if required_fields:
        source_select = build_pruned_temp_cte_source_select(source_sql, target_table, required_fields)
    if not source_select:
        source_select = build_temp_cte_source_select(source_sql, target_table)
    if not source_select:
        return ''

    qualifiers = extract_expression_qualifiers(projected_expression)
    if qualifiers and not set(qualifiers).issubset(select_source_tables(source_select)):
        return ''
    if not select_supports_projected_expression(source_select, projected_expression):
        return ''
    return source_select


def replace_temp_source_with_derived_select(select_sql, temp_source, derived_select):
    """把 SELECT 中的单个 tmp/temp 来源替换为普通派生表。"""
    if not select_sql or not temp_source or not derived_select:
        return ''
    table = temp_source.get('table', '').upper()
    alias = temp_source.get('alias', table).upper()
    if not table or not alias:
        return ''

    pattern = re.compile(
        r'\b(FROM|JOIN)\s+(?:(@?[A-Z_][A-Z0-9_]*)\.)?'
        + re.escape(table)
        + r'\b(?:\s+(?:AS\s+)?'
        r'(?!(?:ON|WHERE|JOIN|LEFT|RIGHT|INNER|FULL|GROUP|ORDER)\b)'
        r'([A-Z_][A-Z0-9_]*))?',
        re.IGNORECASE,
    )
    replacement_select = strip_sql_statement_semicolon(derived_select)
    inner_aliases = set(extract_table_alias_map(replacement_select)[0].keys())
    outer_aliases = set(extract_table_alias_map(select_sql)[0].keys())

    def choose_replacement_alias(matched_alias):
        if matched_alias not in inner_aliases:
            return matched_alias
        base_alias = f"{matched_alias}_SRC"
        candidate = base_alias
        index = 2
        taken_aliases = inner_aliases | (outer_aliases - {matched_alias})
        while candidate in taken_aliases:
            candidate = f"{base_alias}_{index}"
            index += 1
        return candidate

    for match in pattern.finditer(select_sql):
        matched_alias = (match.group(3) or table).upper()
        if matched_alias != alias:
            continue
        replacement_alias = choose_replacement_alias(matched_alias)
        before = select_sql[:match.start()]
        after = select_sql[match.end():]
        if replacement_alias != matched_alias:
            before = re.sub(
                rf'\b{re.escape(matched_alias)}\s*\.',
                f'{replacement_alias}.',
                before,
                flags=re.IGNORECASE,
            )
            after = re.sub(
                rf'\b{re.escape(matched_alias)}\s*\.',
                f'{replacement_alias}.',
                after,
                flags=re.IGNORECASE,
            )
        return (
            before
            + f"{match.group(1).upper()} (\n{replacement_select}\n) {replacement_alias}"
            + after
        )
    return ''


def inline_temp_sources_as_derived_tables(source_sql, select_sql, projection_by_target=None, depth=0):
    """把 SELECT 中可证明的 tmp/temp 来源递归替换为普通派生表。"""
    if not select_sql:
        return ''
    if depth > 5:
        return ''

    projection_by_target = projection_by_target or build_unique_projection_map_by_target(source_sql)
    result = select_sql
    for temp_source in extract_temp_source_aliases(result):
        projection = projection_by_target.get(temp_source['table'])
        if not projection:
            return ''
        derived_select = inline_temp_sources_as_derived_tables(
            source_sql,
            projection.get('select_sql', ''),
            projection_by_target=projection_by_target,
            depth=depth + 1,
        )
        if not derived_select:
            return ''
        result = replace_temp_source_with_derived_select(result, temp_source, derived_select)
        if not result:
            return ''
    result = strip_increment_placeholder_conditions(result)
    return drop_unused_left_joins_for_select_outputs(result)


def extract_ordered_qualified_field_pairs(expression):
    """提取表达式中的 qualifier.field，保留首次出现顺序。"""
    pairs = []
    seen = set()
    for qualifier, field in re.findall(
        r'\b([A-Z_][A-Z0-9_]*)\.([A-Z_][A-Z0-9_]*)\b',
        expression or '',
        re.IGNORECASE,
    ):
        pair = (qualifier.upper(), field.upper())
        if pair in seen:
            continue
        seen.add(pair)
        pairs.append(pair)
    return pairs


def extract_first_then_literal(expression):
    """提取 CASE 表达式第一个 THEN 字面量。"""
    match = re.search(
        r'\bTHEN\s+(?:\'([^\']+)\'|"([^"]+)"|([A-Z0-9_]+))',
        expression or '',
        re.IGNORECASE,
    )
    if not match:
        return ''
    return next((group for group in match.groups() if group), '')


def build_direct_aggregate_ods_query_from_temp_chain(source_sql, projected_expression, value_alias):
    """旧 DF 聚合临时表链路可证明时，生成无 tmp/CTE 的 ODS 聚合查询。"""
    projection_by_target = build_unique_projection_map_by_target(source_sql)
    projected_refs = [
        pair for pair in extract_ordered_qualified_field_pairs(projected_expression)
        if projection_by_target.get(pair[0])
    ]
    if len(projected_refs) != 1:
        return ''

    root_table, root_field = projected_refs[0]
    root_projection = projection_by_target.get(root_table)
    root_expression = (root_projection.get('expression_map') or {}).get(root_field, '') if root_projection else ''
    if not root_expression:
        return ''

    aggregate_refs = [
        pair for pair in extract_ordered_qualified_field_pairs(root_expression)
        if projection_by_target.get(pair[0])
    ]
    if len(aggregate_refs) != 1:
        return ''

    aggregate_table, aggregate_field = aggregate_refs[0]
    aggregate_projection = projection_by_target.get(aggregate_table)
    aggregate_expression = (aggregate_projection.get('expression_map') or {}).get(aggregate_field, '') if aggregate_projection else ''
    if not re.match(r'^\s*(COUNT|SUM|AVG|MAX|MIN)\s*\(', aggregate_expression or '', re.IGNORECASE):
        return ''

    aggregate_select = inline_temp_sources_as_derived_tables(
        source_sql,
        aggregate_projection.get('select_sql', ''),
        projection_by_target=projection_by_target,
    )
    aggregate_select = strip_increment_placeholder_conditions(aggregate_select)
    if not aggregate_select or select_uses_temp_sources(aggregate_select):
        return ''
    if not extract_schema_aware_ods_table_refs(aggregate_select):
        return ''

    positive_literal = extract_first_then_literal(root_expression)
    if not positive_literal:
        return ''

    direct_flag_expression = replace_qualified_refs(
        root_expression,
        {f'{aggregate_table}.{aggregate_field}': f'ODS_AGG.{aggregate_field}'},
    )
    metric_expression = f"SUM(CASE WHEN ({direct_flag_expression}) = '{positive_literal}' THEN 1 ELSE 0 END)"
    metric_expression = simplify_metric_case_conditions(metric_expression)
    return (
        f"SELECT {metric_expression} {value_alias}\n"
        f"FROM (\n{strip_sql_statement_semicolon(aggregate_select)}\n) ODS_AGG;"
    )


PUBLIC_CALIBER_RUNTIME_PLACEHOLDERS = {'@PC_HOSP_SCOPE_SOID'}


def public_caliber_placeholders(sql_text, allowed_placeholders=None):
    """返回需要通过 app_caliber_public 解析的公共口径占位符。"""
    allowed = {
        item.upper()
        for item in set(allowed_placeholders or []) | PUBLIC_CALIBER_RUNTIME_PLACEHOLDERS
    }
    placeholders = ordered_unique_upper(re.findall(r'@PC_[A-Z0-9_]+', sql_text or '', re.IGNORECASE))
    return [placeholder for placeholder in placeholders if placeholder.upper() not in allowed]


def public_caliber_sql_from_row(row):
    if isinstance(row, dict):
        for key, value in row.items():
            if str(key).lower() == 'pub_caliber_sql':
                return value
        return ''
    if isinstance(row, (list, tuple)) and row:
        return row[0]
    return ''


def load_public_caliber_sql(pub_caliber_code, db_config=None):
    """从 app_caliber_public 读取公共口径 SQL 片段。"""
    code = str(pub_caliber_code or '').strip().lstrip('@').upper()
    if not re.fullmatch(r'PC_[A-Z0-9_]+', code):
        raise ValueError(f"公共口径代码 {pub_caliber_code} 非法")
    rows = fetch_metadata_rows(
        """
        SELECT pub_caliber_sql
        FROM app_caliber_public
        WHERE pub_caliber_code = %s
          AND is_del = 0
          AND is_enable = 0
        LIMIT 1
        """,
        (code,),
        db_config=db_config,
    )
    if not rows:
        raise ValueError(f"公共口径 {code} 未在 app_caliber_public 中找到")
    fragment = strip_sql_statement_semicolon(str(public_caliber_sql_from_row(rows[0]) or '')).strip()
    if not fragment:
        raise ValueError(f"公共口径 {code} 的 pub_caliber_sql 为空")
    return fragment


def public_caliber_in_fragment(fragment):
    fragment = strip_sql_statement_semicolon(fragment).strip()
    if fragment.startswith('(') and fragment.endswith(')'):
        return fragment
    return f"({fragment})"


def replace_public_caliber_placeholder(sql_text, placeholder, fragment):
    """替换公共口径占位符；IN 场景自动补齐列表括号。"""
    placeholder_pattern = re.escape(placeholder)
    in_fragment = public_caliber_in_fragment(fragment)
    result = re.sub(
        rf'\bIN\s*\(\s*{placeholder_pattern}\s*\)',
        f"IN {in_fragment}",
        sql_text or '',
        flags=re.IGNORECASE,
    )
    result = re.sub(
        rf'\bIN\s+{placeholder_pattern}\b',
        f"IN {in_fragment}",
        result,
        flags=re.IGNORECASE,
    )
    return re.sub(
        rf'{placeholder_pattern}\b',
        fragment,
        result,
        flags=re.IGNORECASE,
    )


def resolve_public_caliber_placeholders(sql_text, db_config=None, context_label='SQL', allowed_placeholders=None):
    """把 @PC_* 公共口径占位符替换为 app_caliber_public.pub_caliber_sql。"""
    result = sql_text or ''
    for placeholder in public_caliber_placeholders(result, allowed_placeholders=allowed_placeholders):
        code = placeholder.lstrip('@')
        fragment = load_public_caliber_sql(code, db_config=db_config)
        result = replace_public_caliber_placeholder(result, placeholder, fragment)
        print(f"  ✅ {context_label} 公共口径 {placeholder} 已解析为 app_caliber_public.pub_caliber_sql")
    return result


def remaining_unresolved_placeholders(sql_text, allowed_placeholders=None):
    """返回仍未处理的 @ 占位符。"""
    allowed = {item.upper() for item in (allowed_placeholders or [])}
    placeholders = ordered_unique_upper(re.findall(r'@[A-Z_][A-Z0-9_]*', sql_text or '', re.IGNORECASE))
    return [placeholder for placeholder in placeholders if placeholder.upper() not in allowed]


def remaining_unresolved_template_placeholders(sql_text):
    """返回仍未清理的 ${...} 模板占位符。

    平台运行时变量分两类：
      - 编码类（院区/机构/医院编码）：平台跑作业时会填对，放行；
      - 增量时间边界类（${lowerbound} 等）：留着等于漏了增量过滤，仍要拦。
    """
    return list(
        dict.fromkeys(
            match.group(0)
            for match in re.finditer(r'\$\{\s*[A-Z_][A-Z0-9_]*\s*\}', sql_text or '', re.IGNORECASE)
            if normalize_sql_identifier(match.group(0)[2:-1]) not in DATAFACTORY_RUNTIME_TEMPLATE_VARIABLES
        )
    )


ODS_INVISIBLE_ALIAS_FALLBACKS = {
    'EMPLOYEE_INFO': 'TMP_USS_HRC_FINAL',
    'HOS_CLIENTADMISSIONIP': 'TMP_PHARM_QCTAG_INP_AUD_5X_99_FINAL',
}


def repair_invisible_alias_fallbacks(sql_text):
    """把已被内联掉的源表别名替换成当前可见的临时表别名。"""
    if not sql_text:
        return sql_text
    try:
        aliases = {str(a).upper() for a in extract_top_level_table_alias_map(sql_text)[0].keys()}
    except Exception:
        aliases = set()
    for bad_alias, visible_alias in ODS_INVISIBLE_ALIAS_FALLBACKS.items():
        if bad_alias.upper() in aliases:
            continue
        sql_text = re.sub(
            rf'(?i)\b{re.escape(bad_alias)}\s*\.',
            f'{visible_alias}.',
            sql_text,
        )
    # 药事类脚本里常有多个 HOS_CLIENT* 源表别名被内联掉，
    # 若顶层只有一个 TMP_* 可见别名，统一落到该别名。
    tmp_aliases = [a for a in aliases if a.upper().startswith('TMP_')]
    if len(tmp_aliases) == 1:
        sql_text = re.sub(
            r'(?i)\bHOS_CLIENT[A-Z0-9_]*\s*\.',
            f'{tmp_aliases[0]}.',
            sql_text,
        )
    return sql_text


def promote_dangling_boolean_to_where(sql_text):
    """把 FROM 后缺失 WHERE 的 AND/OR 条件提升为 WHERE（完整条件场景）。"""
    if not sql_text:
        return sql_text
    pattern = re.compile(
        r'(?im)(\bFROM\b(?:(?!\bWHERE\b|\bJOIN\b|\bON\b)[^\n;])*)\n(\s*)(AND|OR)\b'
    )
    for _ in range(5):
        replaced, count = pattern.subn(lambda m: f"{m.group(1)}\n{m.group(2)}WHERE", sql_text)
        if not count:
            break
        sql_text = replaced
    return sql_text


def contains_increment_placeholder(text):
    upper = (text or '').upper()
    return any(placeholder in upper for placeholder in INCREMENT_PLACEHOLDERS)


def repair_dangling_comparison_conditions(sql_text):
    """清理增量占位符被剥离后残留的 `AND x >=` 半截条件。

    带括号/跨行的增量条件在只删到占位符时，会留下没有右值的比较，
    生成的 ODS 看似“已生成”但执行报 `operator does not exist`。
    这里删除整条残句，并清掉空的 WHERE/AND 组。
    """
    if not sql_text:
        return sql_text
    result = sql_text
    dangling = re.compile(
        r'(?im)^[ \t]*(?:AND|OR)\b[^\n;]*?(?:>=|<=|<>|!=|>|<|=)[ \t]*(?=(?:\r?\n|\)|;|$))'
    )
    for _ in range(10):
        replaced, count = dangling.subn('', result)
        if not count:
            break
        result = replaced
    result = re.sub(
        r'(?im)^[ \t]*WHERE\b[^\n;]*?(?:>=|<=|<>|!=|>|<|=)[ \t]*(?=(?:\r?\n|\)|;|$))',
        '',
        result,
    )
    # 条件可能从 WHERE 的下一行开始（WHERE 单独占一行），也要删掉：
    # 只删除「以比较符结尾、下一非空行是 UNION/AND/OR/括号/子句关键字」的残行，
    # 避免误删把右值写在下一行的正常条件。
    dangling_line = re.compile(
        r'(?im)^[ \t]*(?![ \t]*(?:SELECT|FROM|WHERE|JOIN|LEFT|RIGHT|INNER|FULL|ON|GROUP|ORDER|HAVING)\b)'
        r'[^\n;()]*?(?:>=|<=|<>|!=|>|<|=)[ \t]*(?=\r?\n[ \t]*(?:UNION\b|INTERSECT\b|EXCEPT\b|AND\b|OR\b|\)|;|$))'
    )
    for _ in range(10):
        replaced, count = dangling_line.subn('', result)
        if not count:
            break
        result = replaced
    result = re.sub(
        r'(?im)\bWHERE\b[ \t]*(?=\r?\n[ \t]*(?:UNION|INTERSECT|EXCEPT|GROUP\s+BY|ORDER\s+BY|HAVING|\)|;|$))',
        '',
        result,
    )
    result = strip_empty_where_boolean_groups(result)
    # 带括号的增量条件组只删到比较符时，会留下没有开括号的孤立 `)`，
    # 交付前必须配平，否则执行报 syntax error at or near ")"。
    return remove_unmatched_trailing_closing_parentheses(result)


def remove_unmatched_trailing_closing_parentheses(sql_text):
    """删除末尾多余的独立右括号行，修复增量条件组被删一半后的括号不配平。"""
    if not sql_text:
        return sql_text
    result = sql_text
    for _ in range(20):
        masked = mask_sql_string_literals(strip_sql_line_comments(result))
        if masked.count('(') >= masked.count(')'):
            break
        closing_lines = list(re.finditer(r'(?m)^[ \t]*\)[ \t]*$', result))
        if not closing_lines:
            break
        last = closing_lines[-1]
        result = result[: last.start()] + result[last.end():]
    return result


def strip_increment_boundary_template_conditions(sql_text):
    """删除引用了 DataFactory 增量边界占位符（${lowerbound} 等）的条件。

    这些占位符由 DataFactory 调度器在跑作业时替换，生成器不负责替换；
    增量过滤本身在指标值核对场景也不适用（核对要全量口径）。
    所以：**连同整条条件一起删掉**，而不是只删占位符留下残句。

    只删「整条条件」是因为 `WHERE a.x BETWEEN ${lowerbound} AND ${upperbound}`
    去掉占位符会变成 `WHERE a.x BETWEEN AND` —— 语法错误。
    """
    if not sql_text:
        return sql_text
    if not contains_increment_boundary_template_placeholder(sql_text):
        return sql_text

    def should_strip(condition):
        return contains_increment_boundary_template_placeholder(condition)

    result = strip_top_level_where_conditions(sql_text, should_strip)
    if not contains_increment_boundary_template_placeholder(result):
        return repair_dangling_comparison_conditions(strip_empty_where_boolean_groups(result))
    # 顶层剥完仍有残留（条件藏在子查询/CTE 里）→ 逐行清理残留占位符所在条件
    return repair_dangling_comparison_conditions(_strip_increment_boundary_placeholder_fragments(result))


def contains_increment_boundary_template_placeholder(text):
    """判断文本里是否出现 DataFactory 增量边界占位符。

    必须**精确匹配** `${NAME}`：子串匹配会把 ${upperbound2} 之类的
    未知变量也当成增量边界，从而被误删。
    """
    if not text:
        return False
    upper = (text or '').upper()
    for name in DATAFACTORY_INCREMENT_TEMPLATE_VARIABLES:
        if re.search(r'\$\{\s*' + re.escape(name) + r'\s*\}', upper):
            return True
    return False


def _strip_increment_boundary_placeholder_fragments(sql_text):
    """把残留的增量边界占位符连同所在片段删除（兜底）。

    顶层 WHERE 已被 strip_top_level_where_conditions 剥掉，这里处理
    藏在子查询/CTE 里的残留。删除范围不能跨越下一个 WHERE/AND/OR，
    否则会把后续业务条件一起吃掉。
    """
    result = sql_text or ''
    boundary_pattern = '|'.join(
        r'\$\{\s*' + re.escape(name) + r'\s*\}'
        for name in sorted(DATAFACTORY_INCREMENT_TEMPLATE_VARIABLES)
    )
    # 删除「从最近的 WHERE/AND/OR 起，到含占位符的那一段结束（含结尾的 AND/OR）」
    pattern = re.compile(
        r'\b(?:WHERE|AND|OR)\b'
        r'(?:(?!\b(?:WHERE|AND|OR)\b)[^()])*?'
        + boundary_pattern
        + r'(?:(?!\b(?:WHERE|AND|OR)\b)[^()])*'
        + r'(?:\bAND\b|\bOR\b)?',
        re.IGNORECASE | re.DOTALL,
    )
    for _ in range(5):
        replaced, count = pattern.subn('', result)
        if not count:
            break
        result = replaced
    result = re.sub(r'\b(?:AND|OR)\b\s*\)', ')', result, flags=re.IGNORECASE)
    result = re.sub(r'\(\s*\)', '()', result)
    # 兜底：仍残留的孤立占位符用中性时间替换。
    # 不能用 NULL：NULL 比较恒为 UNKNOWN，会把整条 ODS 查询过滤成 0 行；
    # 用一个远早于业务数据的时间戳，等价于「不做增量过滤」，保留全量口径。
    for name in DATAFACTORY_INCREMENT_TEMPLATE_VARIABLES:
        result = re.sub(
            r'\$\{\s*' + re.escape(name) + r'\s*\}',
            "'1970-01-01 00:00:00'",
            result,
            flags=re.IGNORECASE,
        )
    return result


def contains_query_scope_filter_placeholder(text):
    """识别只服务查询范围的运行时过滤参数，跨层投影时跳过。"""
    upper = (text or '').upper()
    return any(placeholder in upper for placeholder in QUERY_SCOPE_FILTER_PLACEHOLDERS)


def contains_default_hospital_scope_all_filter(text):
    """识别 UI 默认全量医院过滤，如 HOSPITAL_KEY IN (-1) OR -1 IN (-1)。"""
    if not text:
        return False
    condition = strip_balanced_outer_parentheses(str(text).strip())
    if not re.search(r'\b(?:HOSPITAL_KEY|HOSPITAL_SOID|HOSP_SCOPE_SOID)\b', condition, re.IGNORECASE):
        return False
    if not re.search(r'-1\s+IN\s*\(\s*-1\s*\)', condition, re.IGNORECASE):
        return False
    return bool(
        re.search(
            r'\b(?:[A-Z_][A-Z0-9_]*\s*\.\s*)?'
            r'(?:HOSPITAL_KEY|HOSPITAL_SOID|HOSP_SCOPE_SOID)\s+IN\s*\(\s*-1\s*\)',
            condition,
            re.IGNORECASE,
        )
    )


def contains_query_scope_filter_condition(text):
    """识别只服务当前请求范围的医院过滤条件。"""
    return contains_query_scope_filter_placeholder(text) or contains_default_hospital_scope_all_filter(text)


def contains_query_time_filter_placeholder(text):
    """识别 ADS 查询时间范围参数；DWS 会用原始时间字段重建该条件。"""
    upper = (text or '').upper()
    return any(placeholder in upper for placeholder in QUERY_TIME_FILTER_PLACEHOLDERS)


def is_unsafe_projected_query_time_filter(raw_condition, projected_condition):
    """判断查询时间过滤是否被错误投影为装载时间或 SQL 修饰符表达式。"""
    if not contains_query_time_filter_placeholder(raw_condition):
        return False
    condition = simplify_redundant_expression_parentheses(projected_condition or '')
    match = re.match(r'(?is)^\s*(?P<left>.+?)\s+BETWEEN\s+@kssj\s+AND\s+@jssj\s*$', condition)
    if not match:
        return False

    left_expression = strip_balanced_outer_parentheses(match.group('left').strip())
    if re.search(r'\bDISTINCT\b', left_expression, re.IGNORECASE):
        return True
    if extract_qualified_field_refs(left_expression):
        return False
    default_time_pattern = (
        r'\b(?:NOW|WNBI_NOW|CURRENT_TIMESTAMP|LOCALTIMESTAMP|LOCALTIME|SYSDATE|GETDATE)\s*\('
        r'|\bCURRENT_DATE\b'
    )
    return bool(re.search(default_time_pattern, left_expression, re.IGNORECASE))


def query_time_filter_left_expression(condition):
    """提取 `... BETWEEN @kssj AND @jssj` 查询时间条件左侧表达式。"""
    if not contains_query_time_filter_placeholder(condition):
        return ''
    condition = simplify_redundant_expression_parentheses(condition or '')
    match = re.match(r'(?is)^\s*(?P<left>.+?)\s+BETWEEN\s+@kssj\s+AND\s+@jssj\s*$', condition)
    if not match:
        return ''
    return strip_balanced_outer_parentheses(match.group('left').strip())


def expression_is_current_snapshot_runtime_date(expression):
    """识别旧 DF 抽取中用于当前批次快照落表的运行时日期常量。"""
    expression = strip_balanced_outer_parentheses(expression or '')
    compact = re.sub(r'\s+', '', expression).upper()
    return bool(
        re.fullmatch(
            r"TO_CHAR\((?:NOW|WNBI_NOW|CURRENT_TIMESTAMP|LOCALTIMESTAMP)\(\),'YYYYMMDD'\)",
            compact,
        )
        or re.fullmatch(r"TO_CHAR\(CURRENT_DATE,'YYYYMMDD'\)", compact)
    )


def can_skip_ods_current_snapshot_time_filter(raw_condition, projected_condition, context_label):
    """ODS 反推到当前批次快照日期时删除查询窗口过滤，避免把装载日期当业务时间。"""
    if normalize_layer_label(context_label, '').upper() != 'ODS':
        return False
    if not contains_query_time_filter_placeholder(raw_condition):
        return False
    left_expression = query_time_filter_left_expression(projected_condition)
    return expression_is_current_snapshot_runtime_date(left_expression)


def expression_is_default_query_time(expression):
    """识别不可回溯的运行时默认时间表达式。"""
    expression = strip_balanced_outer_parentheses(expression or '')
    if re.search(r'\bDISTINCT\b', expression, re.IGNORECASE):
        return True
    default_time_pattern = (
        r'\b(?:NOW|WNBI_NOW|CURRENT_TIMESTAMP|LOCALTIMESTAMP|LOCALTIME|SYSDATE|GETDATE)\s*\('
        r'|\bCURRENT_DATE\b'
    )
    return bool(re.search(default_time_pattern, expression, re.IGNORECASE))


def dim_time_snapshot_field_definition(condition):
    """识别由 DIM_TIME.TIME_KEY 承接的查询窗口快照字段。"""
    left_expression = query_time_filter_left_expression(condition)
    if not left_expression:
        return ''
    compact = re.sub(r'\s+', '', left_expression).upper()
    if compact == 'DIM_TIME.TIME_KEY':
        return 'DIM_TIME.TIME_KEY（快照）'
    return ''


def top_level_derived_selects_by_alias(sql_text):
    """返回当前顶层查询中 `FROM/JOIN (SELECT ...) alias` 的 alias -> SELECT 映射。"""
    result = {}
    select_sql = extract_select_from_source_sql(strip_sql_line_comments(sql_text or '')).strip()
    if not select_sql:
        return result
    select_span = find_top_level_select_span(select_sql)
    if not select_span:
        return result
    from_start = find_top_level_keyword(select_sql, select_span[0], (r'\bFROM\b',))
    if from_start == -1:
        return result

    open_index = skip_sql_gap(select_sql, from_start + len('FROM'))
    if open_index < len(select_sql) and select_sql[open_index] == '(':
        inner_start = skip_sql_gap(select_sql, open_index + 1)
        close_index = find_matching_parenthesis(select_sql, open_index)
        if close_index != -1 and re.match(r'\bSELECT\b', select_sql[inner_start:], re.IGNORECASE):
            alias_match = re.match(
                r'\s*(?:AS\s+)?([A-Z_][A-Z0-9_]*)\b',
                select_sql[close_index + 1:],
                re.IGNORECASE,
            )
            if alias_match:
                result[alias_match.group(1).upper()] = select_sql[inner_start:close_index].strip()

    for start, end in iter_top_level_join_spans(select_sql, from_start + len('FROM')):
        parsed = parse_top_level_derived_join(select_sql[start:end])
        if parsed:
            result[parsed['alias'].upper()] = parsed['select_sql']
    return result


def resolve_derived_field_expression(sql_text, qualifier, field, seen=None):
    """把当前查询中的派生表字段反解到其 SELECT 表达式。"""
    qualifier = (qualifier or '').upper()
    field = (field or '').upper()
    if not qualifier or not field:
        return ''
    seen = seen or set()
    key = (id(sql_text), qualifier, field)
    if key in seen:
        return ''
    seen.add(key)

    derived_selects = top_level_derived_selects_by_alias(sql_text)
    derived_select = derived_selects.get(qualifier)
    if not derived_select:
        for nested_select in derived_selects.values():
            nested_expression = resolve_derived_field_expression(
                nested_select,
                qualifier,
                field,
                seen=seen,
            )
            if nested_expression:
                return nested_expression
        return ''
    expression_map = extract_select_expression_map_from_select(derived_select)
    expression = expression_map.get(field, '')
    if not expression:
        return ''

    simple_field_ref = parse_simple_field_reference(expression)
    if simple_field_ref and simple_field_ref[0]:
        nested_qualifier, nested_field = simple_field_ref
        nested_expression = resolve_derived_field_expression(
            derived_select,
            nested_qualifier,
            nested_field,
            seen=seen,
        )
        if nested_expression:
            return nested_expression
    if simple_field_ref and not simple_field_ref[0]:
        nested_derived_selects = top_level_derived_selects_by_alias(derived_select)
        if len(nested_derived_selects) == 1:
            nested_alias = next(iter(nested_derived_selects))
            nested_expression = resolve_derived_field_expression(
                derived_select,
                nested_alias,
                simple_field_ref[1],
                seen=seen,
            )
            if nested_expression:
                return nested_expression
    return expression


def resolve_cte_field_expression(sql_text, qualifier, field, seen=None):
    """把 WITH CTE 输出字段反解到 CTE 内部 SELECT 表达式。"""
    qualifier = (qualifier or '').upper()
    field = (field or '').upper()
    if not qualifier or not field:
        return ''
    seen = seen or set()
    key = (id(sql_text), qualifier, field)
    if key in seen:
        return ''
    seen.add(key)

    cte_selects, final_select = extract_top_level_cte_selects(sql_text)
    if not cte_selects:
        return ''
    cte_name = qualifier
    if final_select:
        alias_to_table, _table_to_alias = extract_table_alias_map(final_select)
        cte_name = normalize_sql_identifier(alias_to_table.get(qualifier, qualifier))
    cte_select = cte_selects.get(cte_name)
    if not cte_select:
        return ''

    expression_map = extract_select_expression_map_from_select(cte_select)
    expression = expression_map.get(field, '')
    if not expression:
        return ''

    refs = extract_ordered_qualified_field_pairs(expression)
    if len(refs) == 1:
        nested_qualifier, nested_field = refs[0]
        nested_expression = resolve_cte_field_expression(
            sql_text,
            nested_qualifier,
            nested_field,
            seen=seen,
        )
        if nested_expression:
            return nested_expression
    return expression


def expand_derived_field_references(expression, sql_text):
    """把表达式中的派生表字段引用展开为派生 SELECT 中的真实表达式。"""
    if not expression or not sql_text:
        return expression

    def replace_field(match):
        qualifier = match.group(1)
        field = match.group(2)
        resolved_expression = resolve_derived_field_expression(sql_text, qualifier, field)
        if not resolved_expression:
            return match.group(0)
        return f"({resolved_expression})"

    expanded = expression
    for _depth in range(5):
        next_expanded = re.sub(
            r'\b([A-Z_][A-Z0-9_]*)\.([A-Z_][A-Z0-9_]*)\b',
            replace_field,
            expanded,
            flags=re.IGNORECASE,
        )
        next_expanded = simplify_redundant_expression_parentheses(next_expanded)
        if next_expanded == expanded:
            return next_expanded
        expanded = next_expanded
    return expanded


def default_query_time_field_definition(sql_text, condition):
    """如果查询时间条件左侧字段定义为运行时默认时间，返回该定义表达式。"""
    left_expression = query_time_filter_left_expression(condition)
    if not left_expression:
        return ''
    if expression_is_default_query_time(left_expression) and not extract_qualified_field_refs(left_expression):
        return left_expression
    for qualifier, field in extract_ordered_qualified_field_pairs(left_expression):
        resolved_expression = resolve_derived_field_expression(sql_text, qualifier, field)
        if resolved_expression and expression_is_default_query_time(resolved_expression):
            return resolved_expression
        resolved_expression = resolve_cte_field_expression(sql_text, qualifier, field)
        if resolved_expression and expression_is_default_query_time(resolved_expression):
            return resolved_expression
    return ''


def query_time_filter_field_name(condition):
    """从查询时间条件左侧提取字段名，用于不可追溯提示。"""
    left_expression = query_time_filter_left_expression(condition)
    if not left_expression:
        return ''
    refs = extract_ordered_qualified_field_pairs(left_expression)
    if refs:
        return refs[0][1]
    simple_match = re.fullmatch(
        r'\s*(?:[A-Z_][A-Z0-9_]*\.)?([A-Z_][A-Z0-9_]*)\s*',
        left_expression,
        re.IGNORECASE,
    )
    if simple_match:
        return simple_match.group(1).upper()
    return left_expression.strip()


def normalize_layer_label(layer_label, fallback):
    label = str(layer_label or fallback or '').strip()
    label = re.sub(r'层$', '', label, flags=re.IGNORECASE)
    return label.upper() if re.fullmatch(r'[A-Z]+', label, re.IGNORECASE) else label


def previous_layer_label(target_layer):
    target = normalize_layer_label(target_layer, '')
    return {
        'DWS': 'ADS',
        'HDW': 'DWS',
        'ODS': 'HDW',
    }.get(target, '上一')


def format_untraceable_time_field_message(condition, default_time_expression, target_layer='', source_layer=''):
    """生成带层级、字段名和默认表达式的不可追溯提示。"""
    target = normalize_layer_label(target_layer, '当前')
    source = normalize_layer_label(source_layer, previous_layer_label(target))
    source_display = source.lower() if re.fullmatch(r'[A-Z]+', source, re.IGNORECASE) else source
    field_name = query_time_filter_field_name(condition) or '查询时间'
    return f"{source_display}层时间字段{field_name}给的是{default_time_expression}，{target}层不可追溯。"


def contains_current_date_increment_condition(text):
    return bool(re.search(CURRENT_DATE_INCREMENT_PATTERN, text or '', re.IGNORECASE))


def contains_runtime_current_date_filter_condition(text):
    """识别 source_sql 中只限定装载运行日的 CURRENT_DATE 过滤。"""
    condition = text or ''
    if not re.search(r'\bCURRENT_DATE\b', condition, re.IGNORECASE):
        return False
    return bool(
        re.search(r'\bREC_DATE\b|\bETL_TIME\b|\bSNAPSHOT_AT\b|\bDATE\s*\(', condition, re.IGNORECASE)
    )


def strip_runtime_current_date_filter_lines(sql_text):
    """删除 source_sql 中按 CURRENT_DATE 限定装载运行日的单行过滤。"""
    if not sql_text or not re.search(r'\bCURRENT_DATE\b', sql_text, re.IGNORECASE):
        return sql_text
    lines = []
    for line in sql_text.splitlines():
        stripped = line.strip()
        if (
            re.match(r'^(?:WHERE|AND|OR)\b', stripped, re.IGNORECASE)
            and contains_runtime_current_date_filter_condition(line)
        ):
            continue
        lines.append(line)
    return strip_empty_where_boolean_groups('\n'.join(lines))


def contains_increment_filter_condition(text):
    return contains_increment_placeholder(text) or contains_current_date_increment_condition(text)


def increment_placeholder_regex():
    return '|'.join(re.escape(placeholder) for placeholder in INCREMENT_PLACEHOLDERS)


def increment_filter_regex():
    patterns = [re.escape(placeholder) for placeholder in INCREMENT_PLACEHOLDERS]
    patterns.append(CURRENT_DATE_INCREMENT_PATTERN)
    return '|'.join(patterns)


def strip_top_level_where_conditions(sql_text, should_strip_condition):
    """从顶层 WHERE 中按布尔条件删除运行时过滤，保留真实业务条件。"""
    if not sql_text:
        return sql_text

    pieces = []
    cursor = 0
    changed = False
    while cursor < len(sql_text):
        where_start = find_top_level_keyword(sql_text, cursor, (r'\bWHERE\b',))
        if where_start < 0:
            pieces.append(sql_text[cursor:])
            break

        pieces.append(sql_text[cursor:where_start])
        condition_start = where_start + len('WHERE')
        condition_end = find_top_level_keyword(
            sql_text,
            condition_start,
            (r'\bGROUP\s+BY\b', r'\bHAVING\b', r'\bORDER\s+BY\b', r'\bLIMIT\b', r'\bUNION\b', r';'),
        )
        if condition_end < 0:
            condition_end = len(sql_text)

        condition_text = sql_text[condition_start:condition_end].strip()
        conditions = split_top_level_boolean_conditions(condition_text)
        if not conditions:
            pieces.append(sql_text[where_start:condition_end])
            cursor = condition_end
            continue

        kept_conditions = [
            (condition_connector, condition)
            for condition_connector, condition in conditions
            if not should_strip_condition(condition)
        ]
        if len(kept_conditions) == len(conditions):
            pieces.append(sql_text[where_start:condition_end])
        elif kept_conditions:
            changed = True
            condition_sql = kept_conditions[0][1]
            for condition_connector, condition in kept_conditions[1:]:
                condition_sql += f" {condition_connector or 'AND'} {condition}"
            pieces.append(f"WHERE {condition_sql}")
        else:
            changed = True
        cursor = condition_end

    return ''.join(pieces) if changed else sql_text


def strip_increment_placeholder_line(line):
    """删除单行 WHERE/AND/OR 中的增量过滤条件，尽量保留同一行其它条件。"""
    if not contains_increment_filter_condition(line):
        return line

    match = re.match(r'^(\s*)(WHERE|AND|OR)\b\s+(.+?)\s*$', line, re.IGNORECASE)
    if not match:
        return '' if contains_current_date_increment_condition(line) else line

    indent, connector, condition_text = match.groups()
    connector_upper = connector.upper()
    condition_text = condition_text.strip()
    semicolon = ';' if condition_text.endswith(';') else ''
    if semicolon:
        condition_text = condition_text[:-1].rstrip()

    if connector_upper != 'WHERE':
        return ''

    tail = ''
    tail_index = find_top_level_keyword(
        condition_text,
        0,
        [r'\bGROUP\s+BY\b', r'\bHAVING\b', r'\bORDER\s+BY\b'],
    )
    if tail_index >= 0:
        tail = condition_text[tail_index:].strip()
        condition_text = condition_text[:tail_index].strip()

    kept_conditions = [
        (condition_connector, condition)
        for condition_connector, condition in split_top_level_boolean_conditions(condition_text)
        if not contains_increment_filter_condition(condition)
    ]
    pieces = []
    if kept_conditions:
        condition_sql = kept_conditions[0][1]
        for condition_connector, condition in kept_conditions[1:]:
            condition_sql += f" {condition_connector or 'AND'} {condition}"
        pieces.append(f"{connector} {condition_sql}")
    if tail:
        pieces.append(tail)
    if not pieces:
        return ''
    return f"{indent}{' '.join(pieces)}{semicolon}"


def strip_query_scope_placeholder_line(line):
    """删除单行 WHERE/AND/OR 中的查询范围运行时过滤条件。"""
    if not contains_query_scope_filter_condition(line):
        return line

    match = re.match(r'^(\s*)(WHERE|AND|OR)\b\s+(.+?)\s*$', line, re.IGNORECASE)
    if not match:
        return line

    indent, connector, condition_text = match.groups()
    connector_upper = connector.upper()
    condition_text = condition_text.strip()
    semicolon = ';' if condition_text.endswith(';') else ''
    if semicolon:
        condition_text = condition_text[:-1].rstrip()

    if connector_upper != 'WHERE':
        return ''

    tail = ''
    tail_index = find_top_level_keyword(
        condition_text,
        0,
        [r'\bGROUP\s+BY\b', r'\bHAVING\b', r'\bORDER\s+BY\b'],
    )
    if tail_index >= 0:
        tail = condition_text[tail_index:].strip()
        condition_text = condition_text[:tail_index].strip()

    kept_conditions = [
        (condition_connector, condition)
        for condition_connector, condition in split_top_level_boolean_conditions(condition_text)
        if not contains_query_scope_filter_condition(condition)
    ]
    pieces = []
    if kept_conditions:
        condition_sql = kept_conditions[0][1]
        for condition_connector, condition in kept_conditions[1:]:
            condition_sql += f" {condition_connector or 'AND'} {condition}"
        pieces.append(f"{connector} {condition_sql}")
    if tail:
        pieces.append(tail)
    if not pieces:
        return ''
    return f"{indent}{' '.join(pieces)}{semicolon}"


def repair_dangling_where_lines(lines):
    """删除清洗后孤立的 WHERE，并把开头 AND/OR 条件转成 WHERE。"""
    repaired = []
    i = 0
    while i < len(lines):
        line = lines[i]
        where_match = re.match(r'^(\s*)WHERE\s*$', line, re.IGNORECASE)
        if not where_match:
            repaired.append(line)
            i += 1
            continue

        next_line = lines[i + 1] if i + 1 < len(lines) else ''
        if not next_line or re.match(
            r'^\s*(?:\)|GROUP\s+BY\b|HAVING\b|ORDER\s+BY\b|UNION\b|LIMIT\b|;)',
            next_line,
            re.IGNORECASE,
        ):
            i += 1
            continue

        connector_match = re.match(r'^\s*(AND|OR)\b\s+(.+)$', next_line, re.IGNORECASE)
        if connector_match:
            repaired.append(f"{where_match.group(1)}WHERE {connector_match.group(2)}")
            i += 2
            continue

        repaired.append(line)
        i += 1
    return repaired


def is_increment_only_boolean_group(group_lines):
    """判断多行括号布尔组是否只包含增量抽取条件。"""
    condition_sql = "\n".join(line.strip() for line in group_lines if line.strip()).strip()
    if not condition_sql or not contains_increment_filter_condition(condition_sql):
        return False
    conditions = split_top_level_boolean_conditions(condition_sql)
    return bool(conditions) and all(
        contains_increment_filter_condition(condition)
        for _connector, condition in conditions
    )


def strip_increment_placeholder_conditions(sql_text):
    """删除抽取 SQL 中无法用于核对的增量过滤条件。"""
    if not sql_text:
        return sql_text

    if not contains_increment_filter_condition(sql_text):
        return sql_text

    sql_text = strip_top_level_where_conditions(sql_text, contains_increment_filter_condition)
    if not contains_increment_filter_condition(sql_text):
        return strip_empty_where_boolean_groups(sql_text)

    filter_pattern = increment_filter_regex()
    kept_lines = []
    pending_removed_where_indent = None
    lines = sql_text.splitlines()
    index = 0
    while index < len(lines):
        line = lines[index]
        original_line = line
        group_match = re.match(r'^(\s*)(WHERE|AND|OR)\b\s*\(\s*$', line, re.IGNORECASE)
        if group_match:
            depth = 1
            group_lines = []
            end_index = index + 1
            while end_index < len(lines):
                group_line = lines[end_index]
                if depth == 1 and re.match(r'^\s*\)\s*;?\s*$', group_line):
                    depth = 0
                    break
                group_lines.append(group_line)
                depth += group_line.count('(') - group_line.count(')')
                if depth <= 0:
                    break
                end_index += 1
            if depth == 0 and is_increment_only_boolean_group(group_lines):
                if group_match.group(2).upper() == 'WHERE':
                    pending_removed_where_indent = group_match.group(1)
                index = end_index + 1
                continue
        if contains_increment_filter_condition(line):
            line = strip_increment_placeholder_line(line)
            if not line and re.match(r'^(\s*)WHERE\b', original_line, re.IGNORECASE):
                pending_removed_where_indent = re.match(r'^(\s*)', original_line).group(1)
                index += 1
                continue
        if not line:
            index += 1
            continue
        if pending_removed_where_indent is not None:
            connector_match = re.match(r'^\s*(AND|OR)\b\s+(.+)$', line, re.IGNORECASE)
            if connector_match:
                line = f"{pending_removed_where_indent}WHERE {connector_match.group(2)}"
            pending_removed_where_indent = None
        kept_lines.append(line)
        index += 1
    kept_lines = repair_dangling_where_lines(kept_lines)
    result = "\n".join(kept_lines)
    result = re.sub(
        rf'\s+\b(AND|OR)\b\s+[^;\n]*(?:{filter_pattern})[^;\n]*(?=(?:\s+\b(?:AND|OR)\b|\s*(?:GROUP\s+BY|HAVING|ORDER\s+BY|;|$)))',
        '',
        result,
        flags=re.IGNORECASE,
    )
    result = re.sub(
        rf'\bWHERE\b\s+[^;\n]*(?:{filter_pattern})[^;\n]*\s*(?=(?:GROUP\s+BY|HAVING|ORDER\s+BY|;|$))',
        '',
        result,
        flags=re.IGNORECASE,
    )
    result = re.sub(
        r'\s+\b(AND|OR)\b\s*\(\s*\)',
        '',
        result,
        flags=re.IGNORECASE | re.DOTALL,
    )
    return normalize_clause_keyword_spacing(result)


def is_increment_time_temp_join(join_sql):
    """识别只用于 ADS 增量时间范围控制的临时表 JOIN。"""
    if not join_sql:
        return False
    match = re.search(
        r'\bJOIN\s+(?:TMP\.)?(TMP_[A-Z0-9_]*INCREMENTTIME[A-Z0-9_]*)\b',
        join_sql,
        re.IGNORECASE,
    )
    if not match:
        return False
    return bool(re.search(r'\bTIME_KEY\b', join_sql, re.IGNORECASE))


def strip_increment_time_temp_joins(sql_tail):
    """删除 ADS 抽取链路中的增量时间临时表 JOIN，保留真实业务 JOIN。"""
    if not sql_tail or not re.search(r'\bTMP_[A-Z0-9_]*INCREMENTTIME[A-Z0-9_]*\b', sql_tail, re.IGNORECASE):
        return sql_tail

    join_spans = iter_top_level_join_spans(sql_tail, 0)
    if not join_spans:
        return sql_tail

    pieces = []
    last = 0
    changed = False
    for start, end in join_spans:
        join_sql = sql_tail[start:end]
        if is_increment_time_temp_join(join_sql):
            pieces.append(sql_tail[last:start])
            last = end
            changed = True
    if not changed:
        return sql_tail
    pieces.append(sql_tail[last:])
    return ''.join(pieces)


def strip_trailing_orphan_comment_lines(sql_text):
    """删除分组裁剪后残留的孤立 SQL 注释前缀。"""
    if not sql_text:
        return sql_text
    lines = sql_text.rstrip().splitlines()
    while lines and re.match(r'^\s*--\s*$', lines[-1]):
        lines.pop()
    return '\n'.join(lines)


def strip_query_scope_placeholder_conditions(sql_text):
    """删除抽取 SQL 中只服务当前请求范围的运行时过滤条件。"""
    if not sql_text:
        return sql_text

    if not contains_query_scope_filter_condition(sql_text):
        return sql_text

    sql_text = strip_top_level_where_conditions(sql_text, contains_query_scope_filter_condition)
    if not contains_query_scope_filter_condition(sql_text):
        return strip_empty_where_boolean_groups(sql_text)

    kept_lines = []
    pending_removed_where_indent = None
    for line in sql_text.splitlines():
        original_line = line
        if contains_query_scope_filter_condition(line):
            line = strip_query_scope_placeholder_line(line)
            if not line and re.match(r'^(\s*)WHERE\b', original_line, re.IGNORECASE):
                pending_removed_where_indent = re.match(r'^(\s*)', original_line).group(1)
                continue
        if not line:
            continue
        if pending_removed_where_indent is not None:
            connector_match = re.match(r'^\s*(AND|OR)\b\s+(.+)$', line, re.IGNORECASE)
            if connector_match:
                line = f"{pending_removed_where_indent}WHERE {connector_match.group(2)}"
            pending_removed_where_indent = None
        kept_lines.append(line)
    return normalize_clause_keyword_spacing("\n".join(repair_dangling_where_lines(kept_lines)))


def normalize_sql_identifier_quotes(sql_text):
    """将 Flink/DataFactory 的反引号标识符转成数据库校验 SQL 可执行的普通标识符。"""
    return re.sub(r'`([A-Z_][A-Z0-9_]*)`', r'\1', sql_text or '', flags=re.IGNORECASE)


SQL_LITERAL_PATTERN = r"(?:'[^']*'|\"[^\"]*\"|[0-9]+(?:\.[0-9]+)?|NULL)"


def normalize_sql_literal_value(literal):
    """把 SQL 字面量归一成可比较值，用于等价 CASE 化简判断。"""
    value = (literal or '').strip()
    if len(value) >= 2 and value[0] == value[-1] and value[0] in ("'", '"'):
        value = value[1:-1]
    return value.upper() if value.upper() == 'NULL' else value


def mask_sql_string_literals(sql_text):
    """用空格遮蔽字符串字面量，避免静态语法检查误扫字符串内容。"""
    return re.sub(
        r"'(?:''|[^'])*'|\"(?:\"\"|[^\"])*\"",
        lambda match: ' ' * len(match.group(0)),
        sql_text or '',
    )


HDW_DIM_TABLE_REF_PATTERN = re.compile(
    r'(?i)(?:\b(?:FROM|JOIN)\s+|,\s*)'
    r'(?:(?:@?[A-Z_][A-Z0-9_]*)\s*\.\s*)*'
    r'(?P<table>DIM_[A-Z0-9_]*)\b(?!\s*\.)'
)


# 业务已确认的「DIM 代理键 -> 事实业务编号」等价改写。
# DIM 代理键由 ODR 维表序列生成，HDW 明细无法复现；对按代理键 COUNT(DISTINCT)
# 的指标，改为按同一业务粒度的事实字段去重，生成 SQL 必须带注释说明。
# 仅对列出的指标生效，避免对其它指标静默改口径。
DIM_SURROGATE_KEY_EQUIVALENTS = (
    {
        'indicator_codes': ('HSI08080040_1', 'HSI08080041_1'),
        'dim_table': 'DIM_LIS_BARCODE_GROUP',
        'surrogate_field': 'BARCODE_GROUP_KEY',
        'equivalent_field': 'BARCODE_GROUP_NO',
    },
)


def rewrite_dim_surrogate_key_metric_expression(expression, caliber_info):
    """把依赖 DIM 代理键的 COUNT(DISTINCT ...) 改写为按事实业务编号去重。"""
    code = str((caliber_info or {}).get('caliber_code') or '').strip().upper()
    if not code or not expression:
        return expression, ''
    for rule in DIM_SURROGATE_KEY_EQUIVALENTS:
        if code not in {item.upper() for item in rule['indicator_codes']}:
            continue
        pattern = re.compile(
            r'(?is)\bDISTINCT\s+(?:(?P<qualifier>[A-Z_][A-Z0-9_]*)\s*\.\s*)?'
            + re.escape(rule['surrogate_field'])
            + r'\b'
        )
        if not pattern.search(expression):
            continue

        def replace(match):
            qualifier = match.group('qualifier')
            prefix = f'{qualifier}.' if qualifier else ''
            return f'DISTINCT {prefix}{rule["equivalent_field"]}'

        rewritten = pattern.sub(replace, expression)
        note = (
            f'{rule["dim_table"]}.{rule["surrogate_field"]} 由维表序列生成、HDW 无法复现，'
            f'按业务确认改为 {rule["equivalent_field"]} 等价去重'
        )
        return rewritten, note
    return expression, ''


def extract_final_select_for_visibility_validation(sql_text):
    """提取交付 SQL 的最终顶层 SELECT，避免把 CTE 内部别名当作外层别名校验。"""
    sql_text = strip_sql_statement_semicolon((sql_text or '').strip())
    if not sql_text:
        return ''
    _cte_selects, final_select = extract_top_level_cte_selects(sql_text)
    if final_select:
        return final_select
    select_span = find_top_level_select_span(sql_text)
    if not select_span:
        return ''
    return extract_sql_statement_from(sql_text, select_span[0]).strip()


def top_level_clause_body(select_sql, keyword_pattern, end_patterns):
    """提取单条 SELECT 中指定顶层子句的内容。"""
    start = find_top_level_keyword(select_sql, 0, (keyword_pattern,))
    if start == -1:
        return ''
    match = re.match(keyword_pattern, select_sql[start:], re.IGNORECASE)
    body_start = start + (match.end() if match else 0)
    end = find_top_level_keyword(select_sql, body_start, end_patterns)
    if end == -1:
        end = len(select_sql)
    return select_sql[body_start:end].strip()


def extract_visibility_qualified_refs(expression):
    """提取需要校验作用域可见性的限定字段引用。"""
    refs = []
    text = mask_sql_string_literals(expression or '')
    text = mask_parenthesized_select_blocks(text)
    pattern = re.compile(r'\b([A-Z_][A-Z0-9_]*)\.([A-Z_][A-Z0-9_]*)\b', re.IGNORECASE)
    for match in pattern.finditer(text):
        next_index = skip_sql_gap(text, match.end())
        if next_index < len(text) and text[next_index] == '(':
            continue
        refs.append((match.group(1).upper(), match.group(2).upper()))
    return refs


def mask_parenthesized_select_blocks(sql_text):
    """屏蔽括号包裹的子查询，顶层别名校验只检查当前 SELECT 作用域。"""
    if not sql_text:
        return ''

    probe = mask_sql_string_literals(sql_text)
    chars = list(sql_text)
    for match in re.finditer(r'\(', probe):
        open_index = match.start()
        inner_start = skip_sql_gap(probe, open_index + 1)
        if not re.match(r'\bSELECT\b', probe[inner_start:], re.IGNORECASE):
            continue
        close_index = find_matching_parenthesis(probe, open_index)
        if close_index == -1:
            continue
        for index in range(open_index, close_index + 1):
            chars[index] = ' '
    return ''.join(chars)


def in_keyword_is_position_argument(sql_text, in_index):
    """判断 IN 是否是 PostgreSQL POSITION(substring IN string) 语法的一部分。"""
    if not sql_text or in_index < 0:
        return False
    depth = 0
    open_index = -1
    i = in_index - 1
    while i >= 0:
        char = sql_text[i]
        if char == ')':
            depth += 1
        elif char == '(':
            if depth == 0:
                open_index = i
                break
            depth -= 1
        i -= 1
    if open_index == -1:
        return False
    close_index = find_matching_parenthesis(sql_text, open_index)
    if close_index != -1 and close_index < in_index:
        return False
    return bool(re.search(r'\bPOSITION\s*$', sql_text[:open_index].rstrip(), re.IGNORECASE))


def validate_top_level_alias_visibility(sql_text, layer='SQL'):
    """校验最终顶层查询中的限定字段别名必须来自当前 FROM/JOIN 可见范围。"""
    final_select = extract_final_select_for_visibility_validation(sql_text)
    if not final_select:
        return

    alias_to_table, _table_to_alias = extract_top_level_table_alias_map(final_select)
    visible_aliases = set(alias_to_table.keys())
    if not visible_aliases:
        return

    clauses = [extract_select_clause(final_select)]
    span = find_select_clause_span(final_select)
    if span:
        for start, end in iter_top_level_join_spans(final_select, span[1]):
            join_sql = final_select[start:end]
            on_start = find_top_level_keyword(join_sql, 0, (r'\bON\b',))
            if on_start != -1:
                clauses.append(join_sql[on_start + len('ON'):])

    clause_end_patterns = (
        r'\bWHERE\b',
        r'\bGROUP\s+BY\b',
        r'\bHAVING\b',
        r'\bORDER\s+BY\b',
        r'\bLIMIT\b',
        r'\bOFFSET\b',
        r';',
    )
    clauses.extend(
        body
        for body in (
            top_level_clause_body(final_select, r'\bWHERE\b', clause_end_patterns[1:]),
            top_level_clause_body(final_select, r'\bGROUP\s+BY\b', clause_end_patterns[2:]),
            top_level_clause_body(final_select, r'\bHAVING\b', clause_end_patterns[3:]),
            top_level_clause_body(final_select, r'\bORDER\s+BY\b', clause_end_patterns[4:]),
        )
        if body
    )

    for clause in clauses:
        for qualifier, field in extract_visibility_qualified_refs(clause):
            if qualifier in visible_aliases:
                continue
            visible_display = ', '.join(sorted(visible_aliases)) or '无'
            raise ValueError(
                f"{layer} SQL 静态校验失败：不可见表别名 {qualifier}。"
                f"引用：{qualifier}.{field}；当前顶层可见别名：{visible_display}"
            )


def validate_generated_sql_syntax_quality(sql_text, layer='SQL'):
    """拦截生成器不应交付的明显非法 SQL 片段。"""
    if not sql_text:
        return sql_text

    layer_upper = str(layer or '').upper()
    if layer_upper == 'ODS' and re.search(r'(?im)^\s*--\s*=+\s*ODS\s+\?+\s+SQL\s*=+\s*$', sql_text):
        raise ValueError(
            "ODS SQL 静态校验失败：坏层标题，必须使用 "
            "-- ===== ODS 层计算 SQL ====="
        )

    cleaned = strip_sql_line_comments(sql_text)
    cleaned = normalize_sql_identifier_quotes(cleaned)
    # DataFactory 增量边界占位符（${lowerbound} 等）不替换也不交付：
    # 连同所在条件一起删除，避免留下残句。
    cleaned = strip_increment_boundary_template_conditions(cleaned)
    scan_text = mask_sql_string_literals(cleaned)
    if layer_upper == 'HDW':
        dim_table_match = HDW_DIM_TABLE_REF_PATTERN.search(scan_text)
        if dim_table_match:
            dim_table = normalize_sql_identifier(dim_table_match.group('table'))
            raise ValueError(
                f"HDW SQL 静态校验失败：禁止引用 DIM_* 表 {dim_table}，"
                "请先在 DWS source_sql 中投影到可追溯的真实 HDW 字段"
            )

    validate_derived_select_output_references(cleaned, layer)
    validate_top_level_alias_visibility(cleaned, layer)
    unresolved_templates = remaining_unresolved_template_placeholders(scan_text)
    if unresolved_templates:
        raise ValueError(
            f"{layer} SQL 静态校验失败：仍包含未解析模板占位符 "
            f"{', '.join(unresolved_templates)}，禁止交付不可执行 SQL"
        )

    if layer_upper == 'ODS':
        if not re.search(r'\bODS_VALUE\b', scan_text, re.IGNORECASE):
            raise ValueError("ODS SQL 静态校验失败：必须输出 ODS_VALUE 指标列")
        if re.search(r'(?i)\b(?:INSERT\s+INTO|DELETE\s+FROM|UPDATE|MERGE\s+INTO)\s+public\.', scan_text):
            raise ValueError("ODS SQL 静态校验失败：禁止写入 public 结果表")
        if re.search(r'(?i)\b(?:FROM|JOIN)\s+public\.[A-Z0-9_]*QCTAG_[A-Z0-9_]*\b', scan_text):
            raise ValueError("ODS SQL 静态校验失败：禁止读取 public HDW 质控结果表作为 ODS 来源")

    if re.search(r'(?im)\bFROM\b(?:(?!\bWHERE\b|\bJOIN\b|\bON\b)[^\n;])*\n\s*(?:AND|OR)\b', scan_text):
        raise ValueError(
            f"{layer} SQL 静态校验失败：FROM 后出现悬挂 AND/OR，"
            "疑似增量 WHERE 被删除后未把剩余条件提升为 WHERE"
        )

    if re.search(
        r'(?i)(?<=[A-Z0-9_)\]])(?:GROUP\s+BY|HAVING|ORDER\s+BY|LIMIT|UNION(?:\s+ALL)?)\b',
        scan_text,
    ):
        raise ValueError(
            f"{layer} SQL 静态校验失败：子句关键字前缺少空格，"
            "疑似运行时过滤条件被删除后 SQL 片段粘连"
        )

    invalid_in_match = None
    for candidate in re.finditer(
        r'(?i)\b(?:NOT\s+)?IN\s+(?!\()(?P<value>@?[A-Z_][A-Z0-9_]*|-?\d+(?:\.\d+)?|NULL)\b',
        scan_text,
    ):
        in_keyword = re.search(r'(?i)\bIN\b', candidate.group(0))
        in_index = candidate.start() + (in_keyword.start() if in_keyword else 0)
        if in_keyword_is_position_argument(scan_text, in_index):
            continue
        invalid_in_match = candidate
        break
    if invalid_in_match:
        raise ValueError(
            f"{layer} SQL 静态校验失败：IN 条件缺少列表括号，"
            f"疑似 IN (...) 被错误简化：IN {invalid_in_match.group('value')}"
        )

    if layer_upper == 'ODS' and re.search(r'(?i)\b(?:FROM|JOIN)\s+(?:TMP|TEMP)\.', scan_text):
        raise ValueError(
            "ODS SQL 静态校验失败：仍引用 tmp/temp schema 临时表；"
            "旧 DataFactory 多段临时表链路应改写为同一 SQL 内的 WITH CTE 后再交付"
        )

    return sql_text


def condition_needs_boolean_parentheses(condition):
    """判断条件作为布尔项替换回表达式时是否需要括号保护优先级。"""
    parts = split_top_level_boolean_conditions(condition)
    return len(parts) > 1


def expression_looks_boolean_condition(expression):
    """粗判 SQL 表达式是否是布尔条件，用于修正 PostgreSQL 不支持的 MAX(boolean)。"""
    text = strip_balanced_outer_parentheses((expression or '').strip())
    if not text or re.match(r'^\s*CASE\b', text, re.IGNORECASE):
        return False
    if len(split_top_level_boolean_conditions(text)) > 1:
        return True
    if re.search(
        r'\bCASE\b.*\b(?:THEN|ELSE)\s+(?:[-+]?\d+(?:\.\d+)?|NULL)\b',
        text,
        re.IGNORECASE | re.DOTALL,
    ):
        return False
    scan_text = mask_sql_string_literals(text)
    if re.search(
        r'\b(?:LIKE|ILIKE|SIMILAR\s+TO|BETWEEN|IN|IS\s+(?:NOT\s+)?(?:NULL|TRUE|FALSE))\b',
        scan_text,
        re.IGNORECASE,
    ):
        return True
    return bool(re.search(r'(?<![<>=!])(?:=|<>|!=|<=|>=|<|>)(?![<>=])', scan_text))


def normalize_boolean_max_aggregate_calls(expression):
    """把 PostgreSQL 不支持的 MAX(boolean_condition) 改成 BOOL_OR(boolean_condition)。"""
    result = expression or ''
    if not result or not re.search(r'\bMAX\s*\(', result, re.IGNORECASE):
        return result

    for _ in range(10):
        pieces = []
        cursor = 0
        changed = False
        for match in re.finditer(r'\bMAX\s*\(', result, re.IGNORECASE):
            if match.start() < cursor:
                continue
            open_index = result.find('(', match.start(), match.end())
            if open_index == -1:
                continue
            close_index = find_matching_parenthesis(result, open_index)
            if close_index == -1:
                continue
            argument = result[open_index + 1:close_index].strip()
            pieces.append(result[cursor:match.start()])
            if expression_looks_boolean_condition(argument):
                pieces.append(f"BOOL_OR({argument})")
                changed = True
            else:
                pieces.append(result[match.start():close_index + 1])
            cursor = close_index + 1
        if not changed:
            return result
        pieces.append(result[cursor:])
        result = ''.join(pieces)
    return result


def simplify_metric_case_conditions(expression):
    """化简可证明等价的投影 CASE flag 比较，保留原始字段条件。

    示例：`(CASE WHEN X = '98175' THEN 1 ELSE NULL END) = 1`
    可安全化简为 `X = '98175'`，用于避免 HDW/ODS 指标 SQL 中嵌套 CASE 过长。
    """
    result = normalize_boolean_max_aggregate_calls(expression or '')
    if not result or 'CASE' not in result.upper():
        return result

    case_compare_pattern = re.compile(
        rf'(?P<prefix>\(*\s*)\bCASE\s+WHEN\s+'
        rf'(?P<condition>(?:(?!\bCASE\b|\bTHEN\b).)+?)'
        rf'\s+THEN\s+(?P<true_literal>{SQL_LITERAL_PATTERN})'
        rf'(?P<body>(?:(?!\bEND\b).)*?)'
        rf'\bEND(?P<suffix>\s*\)*)\s*=\s*'
        rf'(?P<compare_literal>{SQL_LITERAL_PATTERN})',
        re.IGNORECASE | re.DOTALL,
    )

    def replace_match(match):
        true_literal = normalize_sql_literal_value(match.group('true_literal'))
        compare_literal = normalize_sql_literal_value(match.group('compare_literal'))
        if true_literal != compare_literal or true_literal == 'NULL':
            return match.group(0)

        body = match.group('body') or ''
        later_then_literals = re.findall(
            rf'\bTHEN\s+({SQL_LITERAL_PATTERN})',
            body,
            flags=re.IGNORECASE | re.DOTALL,
        )
        if any(normalize_sql_literal_value(item) == compare_literal for item in later_then_literals):
            return match.group(0)

        else_match = re.search(
            rf'\bELSE\s+({SQL_LITERAL_PATTERN})',
            body,
            flags=re.IGNORECASE | re.DOTALL,
        )
        if else_match and normalize_sql_literal_value(else_match.group(1)) == compare_literal:
            return match.group(0)

        condition = strip_balanced_outer_parentheses(match.group('condition').strip())
        condition = re.sub(r'\s+', ' ', condition).strip()
        if condition_needs_boolean_parentheses(condition):
            condition = f"({condition})"
        prefix_open_count = (match.group('prefix') or '').count('(')
        suffix_close_count = (match.group('suffix') or '').count(')')
        preserved_group_prefix = '(' * max(0, prefix_open_count - suffix_close_count)
        preserved_space = ''
        if not preserved_group_prefix and prefix_open_count == 0 and re.search(r'\s', match.group('prefix') or ''):
            preserved_space = ' '
        return f"{preserved_group_prefix}{preserved_space}{condition}"

    for _ in range(20):
        simplified = case_compare_pattern.sub(replace_match, result)
        if simplified == result:
            break
        result = simplified
    return normalize_boolean_max_aggregate_calls(result)


def render_metric_sql_from_source_select(
    source_select_sql,
    metric_expression,
    value_alias,
    strip_grouping=False,
    strip_query_scope_filters=False,
    inner_group_by_expressions=None,
    normalize_inner_group_by_expressions=True,
):
    """复用 source SELECT 的真实 FROM/JOIN/WHERE，只替换 SELECT 指标表达式。"""
    source_select_sql = strip_sql_comments(source_select_sql)
    select_span = find_top_level_select_span(source_select_sql)
    if not select_span:
        return ''
    span = find_select_clause_span(source_select_sql)
    if not span:
        return ''
    prefix = source_select_sql[:select_span[0]].strip() if select_span else ''
    main_select_sql = source_select_sql[select_span[0]:]
    top_alias_to_table, _top_table_to_alias = extract_top_level_table_alias_map(main_select_sql)
    _alias_to_table, table_to_alias = extract_table_alias_map(main_select_sql)
    metric_expression = project_metric_expression_to_final_cte_fields(source_select_sql, metric_expression)
    # 旧 DF 临时表链路有多层 CTE 接力时，单层投影看不穿；
    # 这里再沿 CTE 层逐级追溯，把深层物理表字段改写成最终 CTE 可见列。
    metric_expression = project_metric_expression_through_cte_layers(
        source_select_sql, metric_expression
    )
    metric_expression = normalize_expression_aliases(metric_expression, table_to_alias)
    metric_expression = simplify_metric_case_conditions(metric_expression)
    if str(value_alias or '').upper() in {'HDW_VALUE', 'ODS_VALUE'}:
        metric_expression = normalize_target_value_numeric_comparisons(metric_expression)
        metric_expression = simplify_redundant_expression_parentheses(metric_expression)
    tail = source_select_sql[span[1]:].strip().rstrip(';')
    tail = normalize_expression_aliases(tail, table_to_alias)
    metric_alias_upper = str(value_alias or '').upper()
    nested_aggregate_body = unwrap_single_sum_expression(metric_expression)
    needs_nested_aggregate_split = (
        metric_alias_upper in {'DWS_VALUE', 'HDW_VALUE', 'ODS_VALUE'}
        and bool(nested_aggregate_body)
        and expression_contains_aggregate_call(nested_aggregate_body)
    )
    if strip_grouping and not needs_nested_aggregate_split:
        tail = strip_grouping_tail(tail)
        tail = strip_trailing_orphan_comment_lines(tail)
    tail = normalize_from_join_aliases_to_table_names(tail)
    tail = normalize_datafactory_cte_join_comparisons(tail)
    tail = strip_increment_time_temp_joins(tail)
    tail = strip_increment_placeholder_conditions(tail)
    if strip_query_scope_filters:
        tail = strip_query_scope_placeholder_conditions(tail)
    tail = strip_empty_where_boolean_groups(tail)
    tail = normalize_sql_identifier_quotes(tail)
    top_level_scope_sql = f"SELECT 1\n{tail}"
    visible_alias_to_table, visible_table_to_alias = extract_top_level_table_alias_map(top_level_scope_sql)
    visible_qualifiers = set(visible_alias_to_table.keys()) | set(visible_alias_to_table.values())
    for qualifier, source_table in top_alias_to_table.items():
        if qualifier in visible_qualifiers or qualifier == source_table:
            continue
        if source_table not in visible_alias_to_table.values():
            continue
        target = visible_table_to_alias.get(source_table) or source_table
        tail = re.sub(
            rf'\b{re.escape(qualifier)}\.',
            f'{target}.',
            tail,
            flags=re.IGNORECASE,
        )
    top_level_scope_sql = f"SELECT 1\n{tail}"
    visible_alias_to_table, visible_table_to_alias = extract_top_level_table_alias_map(top_level_scope_sql)
    visible_qualifiers = set(visible_alias_to_table.keys()) | set(visible_alias_to_table.values())
    for qualifier in extract_expression_qualifiers(metric_expression):
        if qualifier in visible_qualifiers:
            continue
        source_table = top_alias_to_table.get(qualifier)
        if not source_table or source_table not in visible_alias_to_table.values():
            continue
        target = visible_table_to_alias.get(source_table) or source_table
        metric_expression = re.sub(
            rf'\b{re.escape(qualifier)}\.',
            f'{target}.',
            metric_expression,
            flags=re.IGNORECASE,
        )
    metric_expression = normalize_expression_to_top_level_visible_aliases(
        metric_expression,
        top_level_scope_sql,
    )
    nested_aggregate_body = unwrap_single_sum_expression(metric_expression)
    needs_nested_aggregate_split = (
        metric_alias_upper in {'DWS_VALUE', 'HDW_VALUE', 'ODS_VALUE'}
        and bool(nested_aggregate_body)
        and expression_contains_aggregate_call(nested_aggregate_body)
    )
    if needs_nested_aggregate_split:
        tail = strip_unbounded_top_level_order_by(tail, source_select_sql)
        inner_expression = strip_balanced_outer_parentheses(nested_aggregate_body)
        group_expression_values = inner_group_by_expressions or []
        if normalize_inner_group_by_expressions:
            group_expression_values = [
                normalize_expression_to_top_level_visible_aliases(
                    normalize_expression_aliases(expr, table_to_alias),
                    top_level_scope_sql,
                )
                for expr in group_expression_values
            ]
        group_by_expressions = ordered_unique(
            expr
            for expr in group_expression_values
            if str(expr or '').strip()
            and not is_static_group_by_constant_expression(expr)
        )
        if group_by_expressions:
            tail = append_group_by_clause(tail, group_by_expressions)
        layer_prefix = metric_alias_upper[:-len('_VALUE')] if metric_alias_upper.endswith('_VALUE') else 'SQL'
        row_alias = f"{layer_prefix}_METRIC_ROW"
        inner_alias = f"{layer_prefix}_METRIC_VALUE"
        rendered = (
            f"SELECT SUM(COALESCE({row_alias}.{inner_alias}, 0)) {value_alias}\n"
            "FROM (\n"
            f"SELECT {inner_expression} {inner_alias}\n"
            f"{tail}\n"
            f") {row_alias};"
        )
    else:
        rendered = f"SELECT {strip_balanced_outer_parentheses(metric_expression)} {value_alias}\n{tail};"
    return f"{prefix}\n{rendered}" if prefix else rendered


def expression_contains_aggregate_call(expression):
    """判断表达式中是否包含 SQL 聚合函数调用。"""
    scan_text = mask_sql_string_literals(expression or '')
    return bool(re.search(r'\b(?:COUNT|SUM|AVG|MIN|MAX)\s*\(', scan_text, re.IGNORECASE))


def append_sql_filter_condition(sql_text, condition):
    """向单条 SELECT SQL 追加顶层过滤条件。"""
    if not sql_text or not condition:
        return sql_text
    sql = sql_text.strip().rstrip(';').strip()
    select_span = find_top_level_select_span(sql)
    where_start = -1
    clause_start = -1
    if select_span:
        from_start = find_top_level_keyword(sql, select_span[0], (r'\bFROM\b',))
        if from_start != -1:
            where_start = find_top_level_keyword(sql, from_start + len('FROM'), (r'\bWHERE\b',))
            clause_start = find_top_level_keyword(
                sql,
                from_start + len('FROM'),
                (r'\bGROUP\s+BY\b', r'\bHAVING\b', r'\bORDER\s+BY\b', r'\bLIMIT\b', r'\bOFFSET\b'),
            )
    connector = "AND" if where_start != -1 else "WHERE"
    if clause_start != -1:
        head = sql[:clause_start].rstrip()
        tail = sql[clause_start:].lstrip()
        return f"{head}\n  {connector} {condition}\n{tail};"
    return f"{sql}\n  {connector} {condition};"


def append_sql_aggregate_filter_condition(sql_text, condition):
    """聚合过滤条件必须追加到 HAVING，不能放进 WHERE。"""
    if not sql_text or not condition:
        return sql_text
    updated = append_having_conditions(sql_text, [condition])
    if not updated:
        return sql_text
    return f"{strip_sql_statement_semicolon(updated).rstrip()};"


def extract_top_level_where_conditions_from_select(select_sql):
    """从单条 SELECT SQL 中提取顶层 WHERE 条件列表。"""
    if not select_sql:
        return []

    select_sql = extract_select_from_source_sql(strip_sql_line_comments(select_sql)).strip()
    if not select_sql:
        return []

    from_start = find_top_level_keyword(select_sql, 0, (r'\bFROM\b',))
    if from_start == -1:
        return []
    where_start = find_top_level_keyword(select_sql, from_start, (r'\bWHERE\b',))
    if where_start == -1:
        return []
    where_end = find_top_level_keyword(
        select_sql,
        where_start + len('WHERE'),
        (r'\bGROUP\s+BY\b', r'\bHAVING\b', r'\bORDER\s+BY\b', r'\bLIMIT\b', r';'),
    )
    if where_end == -1:
        where_end = len(select_sql)

    condition_sql = select_sql[where_start + len('WHERE'):where_end].strip().rstrip(';').strip()
    return [
        condition.strip().rstrip(';').strip()
        for condition in split_top_level_and_conditions(condition_sql)
        if condition.strip()
    ]


def extract_top_level_having_conditions_from_select(select_sql):
    """从单条 SELECT SQL 中提取顶层 HAVING 条件列表。"""
    if not select_sql:
        return []

    select_sql = extract_select_from_source_sql(strip_sql_line_comments(select_sql)).strip()
    if not select_sql:
        return []

    from_start = find_top_level_keyword(select_sql, 0, (r'\bFROM\b',))
    if from_start == -1:
        return []
    having_start = find_top_level_keyword(select_sql, from_start, (r'\bHAVING\b',))
    if having_start == -1:
        return []
    having_end = find_top_level_keyword(
        select_sql,
        having_start + len('HAVING'),
        (r'\bORDER\s+BY\b', r'\bLIMIT\b', r'\bOFFSET\b', r';'),
    )
    if having_end == -1:
        having_end = len(select_sql)

    condition_sql = select_sql[having_start + len('HAVING'):having_end].strip().rstrip(';').strip()
    return [
        condition.strip().rstrip(';').strip()
        for condition in split_top_level_and_conditions(condition_sql)
        if condition.strip()
    ]



def extract_projectable_where_conditions_from_layer_sql(layer_sql, upstream_table='', include_nested_conditions=False):
    """提取上一层计算 SQL 中可投影到当前层的 WHERE 条件。"""
    raw_conditions = extract_top_level_where_conditions_from_select(layer_sql)
    if not include_nested_conditions:
        return raw_conditions

    upstream_table = (upstream_table or '').upper()
    raw_conditions = [
        condition
        for condition in raw_conditions
        if not is_positive_exists_condition(condition)
    ]
    seen = {
        normalize_filter_condition_for_compare(condition)
        for condition in raw_conditions
    }
    layer_sql = strip_sql_line_comments(layer_sql)
    for select_sql in iter_parenthesized_select_statements(layer_sql):
        if upstream_table and upstream_table not in select_source_tables(select_sql):
            continue
        for condition in extract_top_level_where_conditions_from_select(select_sql):
            key = normalize_filter_condition_for_compare(condition)
            if key in seen:
                continue
            raw_conditions.append(condition)
            seen.add(key)
    return raw_conditions


def is_positive_exists_condition(condition):
    """识别可由内部条件单独投影的正向 EXISTS 容器。"""
    condition = strip_balanced_outer_parentheses((condition or '').strip())
    return bool(re.match(r'^EXISTS\s*\(', condition, re.IGNORECASE))


def normalize_filter_condition_for_compare(condition):
    """把过滤条件规整成用于去重比较的稳定形式。"""
    condition = simplify_redundant_expression_parentheses(condition or '')
    condition = normalize_sql_identifier_quotes(condition)
    condition = re.sub(r'\s+', ' ', condition).strip().rstrip(';')
    return condition.upper()


def query_visible_qualifiers(sql_text):
    """提取当前查询顶层 FROM/JOIN 可见的真实表名限定符。"""
    select_sql = strip_sql_line_comments(sql_text or '').strip()
    if not find_top_level_select_span(select_sql):
        select_sql = extract_select_from_source_sql(sql_text)
    if not select_sql:
        return set()
    alias_to_table, _table_to_alias = extract_top_level_table_alias_map(select_sql)
    return set(alias_to_table.keys()) | set(alias_to_table.values())


def repair_single_source_subquery_aliases(expression, outer_visible_qualifiers=None):
    """修复单来源子查询中唯一不可见的误用别名。"""
    result = expression or ''
    outer_visible_qualifiers = set(ordered_unique_upper(outer_visible_qualifiers or []))
    spans = []
    probe = mask_sql_string_literals(result)
    for match in re.finditer(r'\(', probe):
        open_index = match.start()
        inner_start = skip_sql_gap(probe, open_index + 1)
        if not re.match(r'\bSELECT\b', probe[inner_start:], re.IGNORECASE):
            continue
        close_index = find_matching_parenthesis(probe, open_index)
        if close_index != -1:
            spans.append((open_index, inner_start, close_index))

    for open_index, inner_start, close_index in reversed(spans):
        inner_sql = result[inner_start:close_index]
        alias_to_table, table_to_alias = extract_top_level_table_alias_map(inner_sql)
        source_tables = ordered_unique_upper(alias_to_table.values())
        if len(source_tables) != 1:
            continue
        visible = set(alias_to_table.keys()) | set(alias_to_table.values())
        target_alias = table_to_alias.get(source_tables[0]) or source_tables[0]
        unknown = []
        for qualifier, _field in extract_visibility_qualified_refs(inner_sql):
            if qualifier in visible or qualifier in outer_visible_qualifiers:
                continue
            # `schema.table` 是来源限定名，不是字段别名误用。
            if re.search(
                rf'\b(?:FROM|JOIN)\s+{re.escape(qualifier)}\s*\.',
                inner_sql,
                re.IGNORECASE,
            ):
                continue
            unknown.append(qualifier)
        unknown = ordered_unique_upper(unknown)
        if len(unknown) != 1:
            continue
        repaired_inner = re.sub(
            rf'\b{re.escape(unknown[0])}\s*\.',
            f'{target_alias}.',
            inner_sql,
            flags=re.IGNORECASE,
        )
        result = f"{result[:inner_start]}{repaired_inner}{result[close_index:]}"
    return result


def normalize_filter_condition_to_query_aliases(condition, sql_text):
    """把过滤条件中的真实表名限定符改写为当前查询可见别名。"""
    alias_to_table, table_to_alias = extract_top_level_table_alias_map(
        strip_sql_line_comments(sql_text or '').strip()
    )
    condition = repair_single_source_subquery_aliases(
        condition,
        outer_visible_qualifiers=set(alias_to_table.keys()) | set(alias_to_table.values()),
    )
    condition = normalize_expression_tables_to_aliases(condition, table_to_alias)
    return normalize_aggregate_prefixed_qualifiers_to_visible_aliases(
        condition,
        alias_to_table,
        table_to_alias,
    )


def iter_top_level_derived_select_spans(sql_text):
    """返回顶层 FROM/JOIN 派生 SELECT 的位置，用于安全下推过滤条件。"""
    sql_text = sql_text or ''
    select_span = find_top_level_select_span(sql_text)
    if not select_span:
        return []
    from_start = find_top_level_keyword(sql_text, select_span[1], (r'\bFROM\b',))
    if from_start == -1:
        return []

    spans = []
    open_index = skip_sql_gap(sql_text, from_start + len('FROM'))
    if open_index < len(sql_text) and sql_text[open_index] == '(':
        inner_start = skip_sql_gap(sql_text, open_index + 1)
        close_index = find_matching_parenthesis(sql_text, open_index)
        if close_index != -1 and re.match(r'\bSELECT\b', sql_text[inner_start:], re.IGNORECASE):
            alias_match = re.match(
                r'\s*(?:AS\s+)?([A-Z_][A-Z0-9_]*)\b',
                sql_text[close_index + 1:],
                re.IGNORECASE,
            )
            if alias_match:
                spans.append({
                    'alias': alias_match.group(1).upper(),
                    'inner_start': inner_start,
                    'inner_end': close_index,
                })

    for start, end in iter_top_level_join_spans(sql_text, from_start + len('FROM')):
        join_sql = sql_text[start:end]
        join_match = re.match(
            r'\s*((?:LEFT|RIGHT|INNER|FULL)\s+JOIN|JOIN)\s+',
            join_sql,
            re.IGNORECASE,
        )
        if not join_match:
            continue
        rest_start = join_match.end()
        rest = join_sql[rest_start:].lstrip()
        open_rel = rest_start + (len(join_sql[rest_start:]) - len(rest))
        if open_rel >= len(join_sql) or join_sql[open_rel] != '(':
            continue
        inner_rel = skip_sql_gap(join_sql, open_rel + 1)
        close_rel = find_matching_parenthesis(join_sql, open_rel)
        if close_rel == -1 or not re.match(r'\bSELECT\b', join_sql[inner_rel:], re.IGNORECASE):
            continue
        alias_match = re.match(
            r'\s*(?:AS\s+)?([A-Z_][A-Z0-9_]*)\b',
            join_sql[close_rel + 1:],
            re.IGNORECASE,
        )
        if alias_match:
            spans.append({
                'alias': alias_match.group(1).upper(),
                'inner_start': start + inner_rel,
                'inner_end': start + close_rel,
            })
    return spans


def append_projected_filter_condition_to_query_scope(
    sql_text,
    condition,
    target_layer='',
    source_layer='',
):
    """把单个过滤条件追加到当前查询；不可见时尝试下推到唯一派生 SELECT。"""
    sql = (sql_text or '').strip().rstrip(';').strip()
    if not sql or not condition:
        return sql_text, False

    condition = normalize_filter_condition_to_query_aliases(condition, sql)
    is_exists_condition = bool(re.match(r'^\s*EXISTS\s*\(', condition, re.IGNORECASE))
    if not is_exists_condition:
        condition = re.sub(r'\s+', ' ', condition).strip().rstrip(';')
    condition_qualifiers = {
        qualifier for qualifier, _field in extract_visibility_qualified_refs(condition)
    }
    visible_qualifiers = query_visible_qualifiers(sql)

    if is_exists_condition or not condition_qualifiers or condition_qualifiers.issubset(visible_qualifiers):
        if not is_exists_condition:
            default_time_expression = default_query_time_field_definition(sql, condition)
            if default_time_expression:
                if (
                    normalize_layer_label(target_layer, '').upper() == 'ODS'
                    and expression_is_current_snapshot_runtime_date(default_time_expression)
                ):
                    return sql, True
                raise UntraceableTimeFieldError(
                    format_untraceable_time_field_message(
                        condition,
                        default_time_expression,
                        target_layer=target_layer,
                        source_layer=source_layer,
                    )
                )
            if condition_needs_boolean_parentheses(condition):
                condition = f"({condition})"
        key = normalize_filter_condition_for_compare(condition)
        existing_keys = {
            normalize_filter_condition_for_compare(existing)
            for existing in extract_top_level_where_conditions_from_select(sql)
        }
        if key in existing_keys:
            return sql, True
        if expression_contains_aggregate_call(condition):
            existing_having_keys = {
                normalize_filter_condition_for_compare(existing)
                for existing in extract_top_level_having_conditions_from_select(sql)
            }
            if key in existing_having_keys:
                return sql, True
            return append_sql_aggregate_filter_condition(sql, condition), True
        return append_sql_filter_condition(sql, condition), True

    # 若外层只有派生表且该派生表已经输出同名字段，优先把底层别名条件
    # 改写到外层输出字段。这样既保留派生层封装，也避免把本可在外层表达
    # 的过滤条件下推后改变既有 SQL 结构。
    derived_output_matches = []
    for span in iter_top_level_derived_select_spans(sql):
        expression_map = extract_select_expression_map_from_select(
            sql[span['inner_start']:span['inner_end']].strip()
        )
        if not expression_map:
            continue
        rewritten = condition
        replaced = False
        can_rewrite = True
        for qualifier, field in extract_visibility_qualified_refs(condition):
            if qualifier in visible_qualifiers:
                continue
            if field.upper() not in expression_map:
                can_rewrite = False
                break
            rewritten = re.sub(
                rf'\b{re.escape(qualifier)}\s*\.\s*{re.escape(field)}\b',
                f"{span['alias']}.{field}",
                rewritten,
                flags=re.IGNORECASE,
            )
            replaced = True
        if can_rewrite and replaced:
            derived_output_matches.append(rewritten)
    derived_output_matches = ordered_unique(derived_output_matches)
    if len(derived_output_matches) == 1:
        return append_projected_filter_condition_to_query_scope(
            sql,
            derived_output_matches[0],
            target_layer=target_layer,
            source_layer=source_layer,
        )

    # 条件在外层不可见时，允许下推到唯一能够承接它的派生 SELECT。
    # 该规则同时适用于 HDW 和 ODS：历史 DWS source_sql 常把 TMP/TEMP
    # 最终表再包一层派生查询，过滤条件仍使用内层临时表别名。只有一个
    # 派生作用域能够完整接收条件时才改写，多个候选继续拒绝猜测。
    nested_matches = []
    for span in iter_top_level_derived_select_spans(sql):
        inner_sql = sql[span['inner_start']:span['inner_end']].strip()
        updated_inner, handled = append_projected_filter_condition_to_query_scope(
            inner_sql,
            condition,
            target_layer=target_layer,
            source_layer=source_layer,
        )
        if handled:
            nested_matches.append((span, strip_sql_statement_semicolon(updated_inner).strip()))

    if len(nested_matches) == 1:
        span, updated_inner = nested_matches[0]
        updated_sql = (
            sql[:span['inner_start']]
            + updated_inner
            + sql[span['inner_end']:]
        )
        return f"{updated_sql};", True

    return sql_text, False


PROJECTED_ROW_NUMBER_FILTER_PREFIX = '__PROJECTED_ROW_NUMBER_FILTER__'


def projected_row_number_filter_expression(condition):
    """从内部标记中提取已投影的 ROW_NUMBER 窗口表达式。"""
    match = re.match(
        rf'^\s*{PROJECTED_ROW_NUMBER_FILTER_PREFIX}\s*\((.*)\)\s*=\s*1\s*$',
        condition or '',
        re.IGNORECASE | re.DOTALL,
    )
    return match.group(1).strip() if match else ''


def render_query_with_projected_row_number_filter(sql_text, condition):
    """在聚合前重建窗口去重层，避免把 ROW_NUMBER 直接写进 WHERE。"""
    window_expression = projected_row_number_filter_expression(condition)
    sql = strip_sql_statement_semicolon((sql_text or '').strip())
    if not sql or not window_expression:
        return sql_text

    select_span = find_select_clause_span(sql)
    if not select_span:
        raise ValueError('ROW_NUMBER 去重条件投影失败：目标查询缺少可解析 SELECT')
    from_start = find_top_level_keyword(sql, select_span[1], (r'\bFROM\b',))
    if from_start == -1:
        raise ValueError('ROW_NUMBER 去重条件投影失败：目标查询缺少顶层 FROM')

    _modifier, select_items_sql = split_select_modifier_prefix(sql[select_span[0]:select_span[1]].strip())
    select_items = split_sql_csv(select_items_sql)
    if len(select_items) != 1:
        raise ValueError('ROW_NUMBER 去重条件投影失败：目标查询不是单一指标值投影')
    metric_expression, value_alias = split_expression_alias(select_items[0])
    if not metric_expression or re.search(r'\bSELECT\b', metric_expression, re.IGNORECASE):
        raise ValueError('ROW_NUMBER 去重条件投影失败：指标表达式无法安全移到去重外层')

    projected_fields = []
    rewritten_metric = metric_expression
    seen_refs = set()
    for qualifier, field in extract_ordered_qualified_field_pairs(metric_expression):
        key = (qualifier.upper(), field.upper())
        if key in seen_refs:
            continue
        seen_refs.add(key)
        output_field = f"__RN_{len(projected_fields) + 1}_{field.upper()}"
        projected_fields.append(f"{qualifier}.{field} AS {output_field}")
        rewritten_metric = re.sub(
            rf'\b{re.escape(qualifier)}\s*\.\s*{re.escape(field)}\b',
            f'PROJECTED_RN.{output_field}',
            rewritten_metric,
            flags=re.IGNORECASE,
        )

    if not projected_fields:
        projected_fields.append('1 AS __RN_ROW_VALUE')
    inner_tail = sql[from_start:].strip()
    alias_suffix = f" {value_alias}" if value_alias else ''
    return (
        f"SELECT {rewritten_metric}{alias_suffix}\n"
        f"FROM (\n"
        f"    SELECT {', '.join(projected_fields)},\n"
        f"           {window_expression} AS __PROJECTED_RN\n"
        f"    {inner_tail}\n"
        f") PROJECTED_RN\n"
        f"WHERE PROJECTED_RN.__PROJECTED_RN = 1;"
    )


CROSS_LAYER_DIMENSION_PREFIX_RE = re.compile(
    r'^(?:DIM_|DICT_|VW_PC_)', re.IGNORECASE
)


def resolve_scope_local_main_alias(query_sql, field_name, fallback_aliases=()):
    """在查询自身的 FROM/JOIN 作用域里，找承载指定字段的主表别名。

    背景（2026-10-22 实测，DWS_INP_DISCHARGED_D）：
      源 SQL 的 TEMP 表 INSERT 段里出现
        CAST(COALESCE(NULLIF(B.STATISTIC_FLAG, ''), '1') AS NUMERIC(4,0)) AS STATISTIC_FLAG
      但该段的别名只有 TMP（TMP.TMP_HDW_xxx）和 A（INP_DISCHARGE），
      `B` 实际是同文件后续子查询里的别名（INNER JOIN TMP.TMP_HDW_xxx B），
      属于**别名泄漏到外层**。该字段的真实来源是主表 INP_DISCHARGE（A）。

    做法：在本查询的顶层 FROM/JOIN 中，找引用了该字段的别名；
    找不到时，退回到主表类别名（优先与字段来源表对应的那个）。
    """
    if not query_sql:
        return ''
    alias_to_table, table_to_alias = extract_top_level_table_alias_map(query_sql)
    if not alias_to_table:
        return ''

    # 1) 查询里直接引用了 `别名.字段` —— 用它
    pattern = re.compile(
        rf'\b([A-Za-z_][A-Za-z0-9_]*)\s*\.\s*{re.escape(field_name)}\b',
        re.IGNORECASE,
    )
    hits = []
    for match in pattern.finditer(mask_sql_string_literals(query_sql)):
        alias = match.group(1).upper()
        if alias in hits or alias not in alias_to_table:
            continue
        hits.append(alias)
    if len(hits) == 1:
        return hits[0]

    # 2) 字段没被直接引用：按「谁承载同名字段列」判断
    #    临时表（TMP.TMP_HDW_xxx）装载自主表，其列即主表列
    for alias, table in alias_to_table.items():
        if not is_temporary_stage_table_name(table):
            continue
        owner = find_stage_table_origin_table(query_sql, table)
        if owner and owner.upper() in table_to_alias:
            return table_to_alias[owner.upper()]

    # 3) 兜底：调用方指定的候选别名里，取主表类别名
    for alias in fallback_aliases or ():
        upper = str(alias or '').strip().upper()
        if upper in alias_to_table:
            return upper
    return ''


def is_temporary_stage_table_name(table_name):
    """判断是否为 ETL 中间临时表（TMP. / TEMP_ 前缀）。"""
    name = str(table_name or '').strip().upper()
    if not name:
        return False
    tail = name.split('.')[-1]
    return tail.startswith('TMP_') or tail.startswith('TEMP_')


def find_stage_table_origin_table(query_sql, stage_table):
    """找出装载该临时表/CTE 的上游物理表名。

    ETL 链路常是多级的：
      TMP.TMP_HDW_xxx（临时表） ← INP_DISCHARGE（物理表）
      TEMP_DWS_xxx（中间表）    ← TMP.TMP_HDW_xxx（临时表）
    这里逐级向上找到第一个物理表。
    """
    current = str(stage_table or '').strip().upper()
    seen = set()
    for _ in range(6):
        if not current or current in seen:
            return ''
        seen.add(current)
        parent = _find_direct_source_of_stage_table(query_sql, current)
        if not parent:
            return '' if is_temporary_stage_table_name(current) else current
        current = parent
    return '' if is_temporary_stage_table_name(current) else current


def _find_direct_source_of_stage_table(query_sql, stage):
    """找出 stage 这一级的直接上游（表名或别名）。"""
    text = query_sql or ''
    masked = mask_sql_string_literals(text)
    # 形态一：INSERT INTO <stage> (...) SELECT ... FROM <src>
    insert_pattern = re.compile(
        rf'INSERT\s+INTO\s+[^\s(]*{re.escape(stage)}\s*\([^)]*\)\s*SELECT\b',
        re.IGNORECASE | re.DOTALL,
    )
    match = insert_pattern.search(masked)
    if match:
        segment = text[match.end():match.end() + 6000]
        for from_match in re.finditer(r'\bFROM\s+([^\s(]+)', segment, re.IGNORECASE):
            table = from_match.group(1).strip()
            if table and table.upper() != stage:
                return table.upper()
    # 形态二：CREATE TABLE <stage> (...) 之后，某段 SELECT ... FROM <stage>
    #         把它写进最终目标表。数据来源要看**该 SELECT 段自身**的 FROM/JOIN，
    #         而不是最终表的 INSERT 目标。
    create_pattern = re.compile(
        rf'CREATE\s+(?:TEMP\w*\s+)?TABLE\s+[^\s(]*{re.escape(stage)}\b',
        re.IGNORECASE | re.DOTALL,
    )
    create_match = create_pattern.search(masked)
    if create_match:
        tail = text[create_match.end():]
        for use_match in re.finditer(
                rf'\bFROM\s+[^\s(]*{re.escape(stage)}\b', tail, re.IGNORECASE):
            segment = tail[use_match.start():use_match.start() + 8000]
            # 该段 FROM 之后的 JOIN 物理表即数据来源
            # 优先取主表（业务事实表），维表（DIM_/DICT_ 前缀）排在后面
            joined_tables = []
            for join_match in re.finditer(
                    r'\bJOIN\s+([^\s(]+)', segment, re.IGNORECASE):
                table = join_match.group(1).strip()
                if not table:
                    continue
                upper = table.upper()
                if upper == stage or is_temporary_stage_table_name(upper):
                    continue
                joined_tables.append(upper)
            dimension_tables = [
                table for table in joined_tables
                if CROSS_LAYER_DIMENSION_PREFIX_RE.match(table.split('.')[-1])
            ]
            business_tables = [
                table for table in joined_tables if table not in dimension_tables
            ]
            if business_tables:
                return business_tables[0]
            if dimension_tables:
                return dimension_tables[0]
            # 只有 FROM stage 没有 JOIN：找该段 SELECT 里的字段来源别名
            for alias_match in re.finditer(
                    r'\b([A-Za-z_][A-Za-z0-9_]*)\s*\.\s*[A-Za-z_][A-Za-z0-9_]*',
                    segment):
                alias = alias_match.group(1)
                if alias.upper() in {'CAST', 'COALESCE', 'NULLIF', 'CASE', 'SUBSTRING', 'TRIM'}:
                    continue
                if alias.upper() == stage or is_temporary_stage_table_name(alias.upper()):
                    return alias.upper()
            break
    return ''


def find_alias_providing_field(query_sql, field_name):
    """找出在查询中实际引用了该字段的可见别名。

    DWS 抽取脚本里主表常经由临时表（TMP.TMP_HDW_xxx）装载，临时表别名（如 B）
    在 HDW 单表查询中不可见，但其字段投影自主表，最终由主查询别名（如 T）提供。
    以「查询中谁真的引用了这个字段」为准，比按别名形状猜测更可靠。
    """
    if not query_sql or not field_name:
        return ''
    pattern = re.compile(
        rf'\b([A-Za-z_][A-Za-z0-9_]*)\s*\.\s*{re.escape(field_name)}\b',
        re.IGNORECASE,
    )
    hits = []
    for match in pattern.finditer(mask_sql_string_literals(query_sql)):
        alias = match.group(1)
        upper = alias.upper()
        if upper in hits:
            continue
        # 排除函数名与关键字误匹配
        if upper in {'CAST', 'COALESCE', 'NULLIF', 'COALESCE', 'SUBSTRING', 'TRIM', 'CASE'}:
            continue
        hits.append(upper)
    return hits[0] if len(hits) == 1 else ''


def remap_cross_layer_dimension_condition(condition, missing_qualifiers, visible_qualifiers, query_sql='', upstream_source_sql=''):
    """把跨层维表限定符改写为目标查询可见的主表别名。

    背景（2026-10-21 实测）：
      DWS_INP_DISCHARGED_D 抽取脚本第1845 行
        CAST(COALESCE(NULLIF(B.STATISTIC_FLAG, ''), '1') AS NUMERIC(4,0)) AS STATISTIC_FLAG
      其中 B = @HDW_SCHEMA.INP_DISCHARGE（住院出院主表）。
      但同一脚本第 1484/2248 行又 JOIN 了 ODR60.DIM_WARD（病区维表）。
      投影到 HDW 时条件被改写成 DIM_WARD.STATISTIC_FLAG，
      而 HDW 查询里没有 DIM_WARD → 不可见 → 原逻辑直接抛错。

    本函数的处理：
      1. 对不可见限定符，先查它是否属于已知「跨层维表」（DIM_/DICT_ 前缀）；
      2. 从目标查询里找出承载同名字段且可见的表别名；
      3. 存在则把限定符改写为该别名，条件语义保持不变；
      4. 不存在（字段本身不在目标查询里）则返回空，交给调用方按原策略处理。

    ⚠️ 刻意不做的事：跳过该条件。跳过会让统计口径变宽导致重复计数，
       必须在业务确认字段语义后才允许降级。
    """
    if not condition or not missing_qualifiers:
        return ''

    # 不可见限定符分两类处理：
    #   1) 跨层维表（DIM_/DICT_/VW_PC_ 前缀）——沿用原有改写逻辑；
    #   2) 主表/临时表别名（A、B、T 等）——DWS 抽取脚本里临时表别名不可见，
    #      但字段投影自主表，需按「查询中谁真的提供该字段」精确改写。
    dimension_qualifiers = [
        qualifier for qualifier in missing_qualifiers
        if CROSS_LAYER_DIMENSION_PREFIX_RE.match(qualifier)
    ]
    main_qualifiers = [
        qualifier for qualifier in missing_qualifiers
        if qualifier not in dimension_qualifiers
    ]
    if not dimension_qualifiers and not main_qualifiers:
        return ''

    # 同名字段若已被多个不可见维度表引用，无法判断该映射到哪张表的主表字段，
    # 这种情况必须交人工处理，不能随便挑一个。
    normalized_condition = condition
    field_to_qualifiers = defaultdict(set)
    for qualifier in dimension_qualifiers:
        for match in re.finditer(
                rf'\b{re.escape(qualifier)}\s*\.\s*([A-Za-z_][A-Za-z0-9_]*)',
                condition,
                re.IGNORECASE,
        ):
            field_to_qualifiers[match.group(1).upper()].add(qualifier)
    ambiguous = {
        field for field, qualifiers in field_to_qualifiers.items()
        if len(qualifiers) > 1
    }
    if ambiguous:
        return ''

    rewritten = condition
    for qualifier in dimension_qualifiers:
        pattern = re.compile(
            rf'\b{re.escape(qualifier)}\s*\.\s*([A-Za-z_][A-Za-z0-9_]*)',
            re.IGNORECASE,
        )
        for match in list(pattern.finditer(rewritten)):
            field_name = match.group(1)
            if not field_name.upper().endswith(('_FLAG', '_KEY', '_CODE', '_NO', '_ID')):
                continue
            candidates = [
                candidate for candidate in sorted(visible_qualifiers)
                if candidate
                and CROSS_LAYER_DIMENSION_PREFIX_RE.match(candidate) is None
                and not candidate.upper().endswith(('_VALUE', '_RST'))
            ]
            # 同名主表别名优先（限定符与主表同名时最可能是笔误）
            preferred = [
                candidate for candidate in candidates
                if candidate.upper().endswith('_' + field_name.split('_')[0])
                or candidate.upper() == qualifier.upper()
            ]
            chosen = (preferred or candidates or [None])[0]
            if not chosen:
                continue
            rewritten = pattern.sub(
                lambda m, alias=chosen: f'{alias}.{field_name}',
                rewritten,
            )

    # 主表/临时表别名：按「查询中实际提供该字段的可见别名」精确改写。
    # 只有唯一命中时才改写，避免把条件挂到语义不对的表上。
    for qualifier in main_qualifiers:
        pattern = re.compile(
            rf'\b{re.escape(qualifier)}\s*\.\s*([A-Za-z_][A-Za-z0-9_]*)',
            re.IGNORECASE,
        )
        for match in list(pattern.finditer(rewritten)):
            field_name = match.group(1)
            provider = find_alias_providing_field(query_sql, field_name)
            if not provider:
                # 查询里没人引用该字段：若不可见别名指向 ETL 临时表，
                # 沿「临时表 → 源头物理表 → 可见别名」继续追溯。
                provider = resolve_stage_table_provider_alias(
                    query_sql, qualifier, field_name, visible_qualifiers,
                    upstream_source_sql=upstream_source_sql,
                )
            if not provider or provider.upper() == qualifier.upper():
                continue
            rewritten = pattern.sub(
                lambda m, alias=provider: f'{alias}.{field_name}',
                rewritten,
            )
    return rewritten if rewritten != condition else ''


def _find_alias_table_in_source_sql(source_sql, qualifier, field_name=''):
    """在源 SQL 全文里查出某别名指向的表（含嵌套子查询里的定义）。

    extract_table_alias_map 只解析顶层 FROM/JOIN，嵌套段里的别名会漏掉。
    这里用正则全文扫描，命中第一个即可。

    给了 field_name 时，只有**该别名定义的表真的带这个字段**才算数 ——
    同一别名可能出现在多段（甚至指向不带该字段的表），
    按字段判定才不会挂错表。
    """
    qualifier = str(qualifier or '').upper()
    if not qualifier or not source_sql:
        return ''
    pattern = re.compile(
        r'(?:\bFROM|\bJOIN)\s+([^\s(]+)\s+([A-Za-z_][A-Za-z0-9_]*)\b',
        re.IGNORECASE,
    )
    fallback = ''
    for match in pattern.finditer(mask_sql_string_literals(source_sql)):
        if match.group(2).upper() != qualifier:
            continue
        table = match.group(1).strip()
        if not table:
            continue
        if not fallback:
            fallback = table.upper()
        if field_name and _alias_defines_field(source_sql, match.start(), qualifier, field_name):
            return table.upper()
    return fallback


def find_field_origin_table(source_sql, stage_table, field_name, depth=0):
    """按字段逐层追溯其来源物理表。

    ETL 链路的字段来源是「接力」的：
      TEMP_DWS_xxx.STATISTIC_FLAG  ←  TMP_HDW_xxx(B).STATISTIC_FLAG  ←  INP_DISCHARGE
    单看表名找不到关系，必须顺着字段的投影表达式一层层往上追。

    限定在「装载该 stage 的 SELECT 段」内解析别名，避免全量 SQL 里同名别名串味。
    """
    if not source_sql or not field_name or depth > 5:
        return ''
    text = source_sql or ''
    stage = str(stage_table or '').strip().upper()
    segment = _find_stage_load_segment(text, stage) or text
    pattern = re.compile(
        rf'\b([A-Za-z_][A-Za-z0-9_]*)\s*\.\s*{re.escape(field_name)}\b',
        re.IGNORECASE,
    )
    for match in pattern.finditer(mask_sql_string_literals(segment)):
        alias = match.group(1).upper()
        if alias in {'CAST', 'COALESCE', 'NULLIF', 'CASE', 'SUBSTRING', 'TRIM'}:
            continue
        if alias == stage:
            continue
        table = _find_alias_table_in_source_sql(segment, alias, field_name)
        if not table:
            continue
        if not is_temporary_stage_table_name(table):
            return table
        # 仍是临时表：继续往下一层追
        nested = find_field_origin_table(text, table, field_name, depth + 1)
        if nested:
            return nested
        origin = find_stage_table_origin_table(text, table)
        if origin:
            return origin
    return ''


def _find_stage_load_segment(query_sql, stage):
    """找出装载 stage 的那段 SELECT 语句文本。

    优先用 extract_insert_projection_maps 定位（它按 INSERT 目标表切段，
    能准确区分「写 TEMP 表」与「写最终表」两段），失败再退回文本扫描。
    """
    text = query_sql or ''
    stage_key = str(stage or '').strip().upper()
    try:
        for projection in extract_insert_projection_maps(text):
            target = str(projection.get('target_table') or '').strip().upper()
            if target != stage_key:
                continue
            select_sql = projection.get('select_sql') or ''
            if select_sql:
                return select_sql
    except Exception:
        pass
    masked = mask_sql_string_literals(text)
    for use_match in re.finditer(
            rf'\bFROM\s+[^\s(]*{re.escape(stage)}\b', masked, re.IGNORECASE):
        start = use_match.start()
        select_at = text.rfind('SELECT', 0, start)
        if select_at < 0:
            continue
        tail = masked[select_at:]
        end_match = re.search(
            r'\n\s*(?:INSERT\s+INTO|CREATE\s+(?:TEMP\w*\s+)?TABLE|DROP\s+TABLE)',
            tail,
            re.IGNORECASE,
        )
        end = select_at + (end_match.start() if end_match else len(tail))
        return text[select_at:end]
    return ''


def _alias_defines_field(source_sql, position, qualifier, field_name):
    """判断该别名的定义处所在段里是否出现 `别名.字段`。

    只看定义处**之后**的一段（到下一个 FROM/JOIN 定义为止），
    避免把后面别的段里的同名引用算进来。
    """
    window = source_sql[position:position + 20000]
    # 截到下一个别名定义为止
    next_def = re.search(
        r'(?:\bFROM|\bJOIN)\s+[^\s(]+\s+[A-Za-z_][A-Za-z0-9_]*\b',
        mask_sql_string_literals(window),
        re.IGNORECASE,
    )
    if next_def:
        window = window[:next_def.start()]
    pattern = re.compile(
        rf'\b{re.escape(qualifier)}\s*\.\s*{re.escape(field_name)}\b',
        re.IGNORECASE,
    )
    return bool(pattern.search(mask_sql_string_literals(window)))


def _table_carries_field(source_sql, table_name, field_name):
    """判断该表（按别名或表名）在源 SQL 里是否真的出现过 `表.字段` 引用。"""
    if not source_sql or not table_name or not field_name:
        return False
    key = str(table_name).strip().upper().split('.')[-1]
    pattern = re.compile(
        rf'\b{re.escape(key)}\s*\.\s*{re.escape(field_name)}\b',
        re.IGNORECASE,
    )
    return bool(pattern.search(mask_sql_string_literals(source_sql)))


def find_table_providing_field(source_sql, field_name, exclude_tables=()):
    """找出源 SQL 里真正提供该字段的物理表（按引用次数排序）。

    用于处理「别名泄漏」：条件里的 `B.STATISTIC_FLAG` 中 B 未定义，
    但该字段客观上来自某张物理表，按引用即可定位。
    """
    if not source_sql or not field_name:
        return ''
    pattern = re.compile(
        rf'\b([A-Za-z_][A-Za-z0-9_]*)\s*\.\s*{re.escape(field_name)}\b',
        re.IGNORECASE,
    )
    alias_pattern = re.compile(
        r'(?:\bFROM|\bJOIN)\s+([^\s(]+)\s+([A-Za-z_][A-Za-z0-9_]*)\b',
        re.IGNORECASE,
    )
    alias_to_table = {}
    for match in alias_pattern.finditer(mask_sql_string_literals(source_sql)):
        alias_to_table[match.group(2).upper()] = match.group(1).strip().upper()
    counts = Counter()
    for match in pattern.finditer(mask_sql_string_literals(source_sql)):
        alias = match.group(1).upper()
        table = alias_to_table.get(alias)
        if not table:
            continue
        key = table.split('.')[-1]
        if key in {str(item).upper().split('.')[-1] for item in exclude_tables}:
            continue
        counts[key] += 1
    if not counts:
        return ''
    return counts.most_common(1)[0][0]


def resolve_stage_table_provider_alias(query_sql, qualifier, field_name, visible_qualifiers, upstream_source_sql=''):
    """不可见别名指向 ETL 临时表时，追溯到其源头物理表在查询中的可见别名。

    背景（2026-10-22 实测，DWS_INP_DISCHARGED_D → HDW）：
      投影后的条件带 `T.STATISTIC_FLAG`，T = TMP.TEMP_DWS_INP_DISCHARGED_D。
      HDW 单表查询里 T 不可见，但该临时表由 INP_DISCHARGE 装载，
      INP_DISCHARGE 在 HDW 查询中的别名是 A —— 条件应改写为 A.STATISTIC_FLAG。
    """
    if not query_sql or not qualifier:
        return ''
    qualifier = str(qualifier).upper()
    visible = {str(item or '').strip().upper() for item in (visible_qualifiers or [])}
    alias_to_table, _table_to_alias = extract_top_level_table_alias_map(query_sql)
    table = alias_to_table.get(qualifier) or ''

    # 目标查询里找不到该别名时，到上游 source_sql 里查它指向哪张表
    if not table and upstream_source_sql:
        table = _find_alias_table_in_source_sql(upstream_source_sql, qualifier, field_name)
    # 该别名的表若并不承载这个字段（同名别名多义 / 源 SQL 别名泄漏），
    # 按「谁真正提供该字段」重新定位物理表。
    if table and field_name and not _table_carries_field(
            upstream_source_sql or query_sql, table, field_name):
        alternative = find_table_providing_field(
            upstream_source_sql or query_sql, field_name, exclude_tables=(table,)
        )
        if alternative:
            table = alternative
    if not table:
        # 别名在源 SQL 里根本没有定义（别名泄漏）：
        # 按「谁真正提供该字段」定位物理表
        table = find_table_providing_field(upstream_source_sql or query_sql, field_name)
    if not table:
        return ''
    if not is_temporary_stage_table_name(table):
        # 不是临时表：若表名本身在目标查询可见，直接用表名
        table_key = table.upper().split('.')[-1]
        if table_key in visible:
            return table_key
        for alias, aliased_table in alias_to_table.items():
            if str(aliased_table).upper().split('.')[-1] == table_key and alias.upper() in visible:
                return alias.upper()
        return ''

    # 临时表 → 源头物理表
    # 字段级追溯优先：它能区分「该临时表的这一个字段具体来自哪张表」，
    # 比表级追溯（只能看到 JOIN 到的维表）更准。
    origin = find_field_origin_table(upstream_source_sql or query_sql, table, field_name)
    if not origin:
        origin = find_stage_table_origin_table(upstream_source_sql or query_sql, table)
    if not origin:
        return ''
    origin_key = origin.upper().split('.')[-1]
    if origin_key in visible:
        return origin_key
    for alias, aliased_table in alias_to_table.items():
        aliased_key = str(aliased_table).upper().split('.')[-1]
        if aliased_key == origin_key and alias.upper() in visible:
            return alias.upper()
    return ''


def quote_string_is_del_literals(sql_text):
    """BASEDATA_ORGANIZATION.IS_DEL 是字符型列，数值字面量必须加引号。

    HDW 的 IS_DEL=0 过滤投影到 ODS 时可能落到机构维表上；直接拼 0 会在
    PostgreSQL/Greenplum 报 ``character varying = integer``，需要生成 '0'。
    """
    if not sql_text:
        return sql_text
    return re.sub(
        r'\b(BASEDATA_ORGANIZATION)\.(IS_DEL)\s*=\s*0\b',
        r"\1.\2 = '0'",
        sql_text,
        flags=re.IGNORECASE,
    )


def append_projected_filter_conditions(
    sql_text,
    projected_conditions,
    skip_invisible_conditions=False,
    target_layer='',
    source_layer='',
    upstream_source_sql='',
):
    """向查询追加投影后的过滤条件，跳过已存在条件。"""
    if not sql_text or not projected_conditions:
        return sql_text

    result = sql_text
    row_number_conditions = []

    for condition in projected_conditions:
        if projected_row_number_filter_expression(condition):
            row_number_conditions.append(condition)
            continue
        condition = simplify_redundant_expression_parentheses(condition or '')
        condition = condition.strip().rstrip(';')
        condition = re.sub(r'\s+', ' ', condition).strip().rstrip(';')
        condition = quote_string_is_del_literals(condition)
        if not condition:
            continue
        snapshot_definition = dim_time_snapshot_field_definition(condition)
        if snapshot_definition:
            raise UntraceableTimeFieldError(
                format_untraceable_time_field_message(
                    condition,
                    snapshot_definition,
                    target_layer=target_layer,
                    source_layer=source_layer,
                )
            )
        updated_result, handled = append_projected_filter_condition_to_query_scope(
            result,
            condition,
            target_layer=target_layer,
            source_layer=source_layer,
        )
        if handled:
            result = updated_result
            continue

        normalized_condition = normalize_filter_condition_to_query_aliases(condition, result)
        condition_qualifiers = {
            qualifier for qualifier, _field in extract_visibility_qualified_refs(normalized_condition)
        }
        visible_qualifiers = query_visible_qualifiers(result)
        if condition_qualifiers and not condition_qualifiers.issubset(visible_qualifiers):
            missing = sorted(condition_qualifiers - visible_qualifiers)
            remapped = remap_cross_layer_dimension_condition(
                normalized_condition, missing, visible_qualifiers,
                query_sql=result, upstream_source_sql=upstream_source_sql,
            )
            if remapped:
                # 跨层维表字段已映射到主表可见别名，条件语义不变，继续追加
                updated_result, handled = append_projected_filter_condition_to_query_scope(
                    result,
                    remapped,
                    target_layer=target_layer,
                    source_layer=source_layer,
                )
                if handled:
                    result = updated_result
                    continue
                normalized_condition = remapped
            elif skip_invisible_conditions:
                continue
            else:
                raise ValueError(
                    f"过滤条件投影失败：投影后条件引用了当前查询不可见的表别名 "
                    f"{', '.join(missing)}，禁止生成。条件：{condition}"
                )

    for condition in row_number_conditions:
        result = render_query_with_projected_row_number_filter(result, condition)
    return result


def raise_if_projected_conditions_use_default_query_time(
    sql_text,
    projected_conditions,
    target_layer='',
    source_layer='',
):
    """在追加前先识别派生默认时间字段，避免被后续来源选择错误掩盖。"""
    if not sql_text or not projected_conditions:
        return
    for condition in projected_conditions:
        condition = simplify_redundant_expression_parentheses(condition or '')
        condition = re.sub(r'\s+', ' ', condition.strip().rstrip(';')).strip()
        if not condition or re.match(r'^\s*EXISTS\s*\(', condition, re.IGNORECASE):
            continue
        default_time_expression = (
            dim_time_snapshot_field_definition(condition)
            or default_query_time_field_definition(sql_text, condition)
        )
        if default_time_expression:
            raise UntraceableTimeFieldError(
                format_untraceable_time_field_message(
                    condition,
                    default_time_expression,
                    target_layer=target_layer,
                    source_layer=source_layer,
                )
            )


def find_metric_row_inner_select_span(sql_text):
    """返回 DWS/ODS 两层聚合查询中内层 SELECT 的文本区间。"""
    if not sql_text:
        return None
    sql = sql_text.strip().rstrip(';').strip()
    select_span = find_top_level_select_span(sql)
    if not select_span:
        return None
    from_start = find_top_level_keyword(sql, select_span[0], (r'\bFROM\b',))
    if from_start == -1:
        return None
    open_index = skip_sql_gap(sql, from_start + len('FROM'))
    if open_index >= len(sql) or sql[open_index] != '(':
        return None
    close_index = find_matching_parenthesis(sql, open_index)
    if close_index == -1:
        return None
    inner_start = skip_sql_gap(sql, open_index + 1)
    if not re.match(r'\bSELECT\b', sql[inner_start:], re.IGNORECASE):
        return None
    alias_start = skip_sql_gap(sql, close_index + 1)
    if not re.match(r'\b(?:DWS|HDW|ODS)_METRIC_ROW\b', sql[alias_start:], re.IGNORECASE):
        return None
    return inner_start, close_index


def replace_metric_row_inner_select(sql_text, inner_sql):
    span = find_metric_row_inner_select_span(sql_text)
    if not span:
        return sql_text
    stripped = sql_text.strip()
    has_semicolon = stripped.endswith(';')
    sql = stripped.rstrip(';').strip()
    updated = f"{sql[:span[0]]}{inner_sql.strip().rstrip(';')}{sql[span[1]:]}"
    return f"{updated};" if has_semicolon else updated


def append_metric_row_inner_filter_condition(sql_text, condition):
    span = find_metric_row_inner_select_span(sql_text)
    if not span:
        return append_sql_filter_condition(sql_text, condition)
    sql = sql_text.strip().rstrip(';').strip()
    inner_sql = sql[span[0]:span[1]].strip()
    updated_inner = append_sql_filter_condition(inner_sql, condition)
    return replace_metric_row_inner_select(sql_text, updated_inner)


def append_metric_row_inner_projected_filter_conditions(
    sql_text,
    projected_conditions,
    skip_invisible_conditions=False,
    target_layer='',
    source_layer='',
):
    span = find_metric_row_inner_select_span(sql_text)
    if not span:
        return append_projected_filter_conditions(
            sql_text,
            projected_conditions,
            skip_invisible_conditions,
            target_layer=target_layer,
            source_layer=source_layer,
        )
    sql = sql_text.strip().rstrip(';').strip()
    inner_sql = sql[span[0]:span[1]].strip()
    updated_inner = append_projected_filter_conditions(
        inner_sql,
        projected_conditions,
        skip_invisible_conditions=skip_invisible_conditions,
        target_layer=target_layer,
        source_layer=source_layer,
    )
    return replace_metric_row_inner_select(sql_text, updated_inner)


def sql_scalar_literal(value):
    """渲染简单 SQL 字面量。"""
    if value is None:
        return 'NULL'
    text = str(value).strip()
    if re.fullmatch(r'-?\d+(?:\.\d+)?', text):
        return text
    return "'" + text.replace("'", "''") + "'"


def sql_string_literal(value):
    """渲染字符串 SQL 字面量。"""
    return "'" + str(value).replace("'", "''") + "'"


def parse_simple_sql_literal(literal):
    """解析简单数字或字符串 SQL 字面量；复杂表达式返回 (None, False)。"""
    text = (literal or '').strip()
    if not text:
        return None, False
    if len(text) >= 2 and text[0] == text[-1] and text[0] in ("'", '"'):
        return text[1:-1].replace(text[0] * 2, text[0]), True
    if re.fullmatch(r'-?\d+(?:\.\d+)?', text):
        return text, True
    return None, False


def parse_simple_sql_literal_list(values_sql):
    values = []
    for item in split_sql_csv(values_sql or ''):
        value, ok = parse_simple_sql_literal(item)
        if not ok:
            return []
        values.append(value)
    return values


def parse_dimension_key_filter_condition(condition):
    """识别已投影到 DIM KEY 的简单 IN/= 过滤条件。"""
    condition = strip_balanced_outer_parentheses((condition or '').strip())
    if not condition:
        return None

    for dimension_table, config in DIMENSION_KEY_CODE_TABLES.items():
        key_field = config['key_field']
        field_expr = (
            rf'(?:COALESCE\s*\(\s*{re.escape(dimension_table)}\.{re.escape(key_field)}\s*,\s*0\s*\)'
            rf'|{re.escape(dimension_table)}\.{re.escape(key_field)})'
        )
        in_match = re.match(
            rf'^\s*{field_expr}\s+IN\s*\((?P<values>.*)\)\s*$',
            condition,
            re.IGNORECASE | re.DOTALL,
        )
        if in_match:
            values = parse_simple_sql_literal_list(in_match.group('values'))
            if values:
                return {
                    'dimension_table': dimension_table,
                    'operator': 'IN',
                    'values': values,
                }

        equals_match = re.match(
            rf'^\s*{field_expr}\s*=\s*(?P<value>.+?)\s*$',
            condition,
            re.IGNORECASE | re.DOTALL,
        )
        if equals_match:
            value, ok = parse_simple_sql_literal(equals_match.group('value'))
            if ok:
                return {
                    'dimension_table': dimension_table,
                    'operator': '=',
                    'values': [value],
                }
    return None


def dimension_table_qualifiers_in_source(upstream_table, upstream_source_sql, dimension_table):
    """返回 DWS source_sql 中指定维表的表名和别名，用于识别 KEY 条件。"""
    qualifiers = {normalize_sql_identifier(dimension_table)}
    source_select = extract_select_from_insert_target(
        strip_sql_line_comments(upstream_source_sql or ''),
        upstream_table,
    )
    alias_to_table, _table_to_alias = extract_table_alias_map(source_select)
    dimension_table = normalize_sql_identifier(dimension_table)
    for alias, table in alias_to_table.items():
        if normalize_sql_identifier(table) == dimension_table:
            qualifiers.add(normalize_sql_identifier(alias))
    return [qualifier for qualifier in ordered_unique_upper(qualifiers) if qualifier]


def dimension_key_field_pattern(qualifier, key_field):
    qualified_field = rf'{re.escape(qualifier)}\s*\.\s*{re.escape(key_field)}'
    base_field = rf'(?:COALESCE\s*\(\s*{qualified_field}\s*,\s*0\s*\)|{qualified_field})'
    return rf'(?:\(\s*{base_field}\s*\)|{base_field})'


def project_dimension_key_expression_through_extract_sql(expression, upstream_table, upstream_source_sql):
    """把 DIM KEY 的简单 IN/= 条件改写为 DWS source_sql 中可追溯的 HDW 编码字段条件。"""
    result = expression or ''
    if not result or not upstream_source_sql:
        return result

    for dimension_table, config in DIMENSION_KEY_CODE_TABLES.items():
        key_field = config['key_field']
        code_field = config['code_field']
        source_code_expression = find_dimension_code_source_expression(
            upstream_table,
            upstream_source_sql,
            dimension_table,
            code_field,
        )
        if not source_code_expression:
            continue
        qualifiers = dimension_table_qualifiers_in_source(upstream_table, upstream_source_sql, dimension_table)
        for qualifier in sorted(qualifiers, key=len, reverse=True):
            field_expr = dimension_key_field_pattern(qualifier, key_field)

            def replace_in(match, dimension_table=dimension_table, source_code_expression=source_code_expression):
                values = parse_simple_sql_literal_list(match.group('values'))
                if not values:
                    return match.group(0)
                code_values = query_dimension_code_values(dimension_table, values)
                if not code_values:
                    return match.group(0)
                if len(code_values) == 1:
                    return f"{source_code_expression} = {sql_string_literal(code_values[0])}"
                return (
                    f"{source_code_expression} IN "
                    f"({', '.join(sql_string_literal(value) for value in code_values)})"
                )

            result = re.sub(
                rf'(?P<field>{field_expr})\s+IN\s*\((?P<values>[^()]*)\)',
                replace_in,
                result,
                flags=re.IGNORECASE,
            )

            def replace_equals(match, dimension_table=dimension_table, source_code_expression=source_code_expression):
                value, ok = parse_simple_sql_literal(match.group('value'))
                if not ok:
                    return match.group(0)
                code_values = query_dimension_code_values(dimension_table, [value])
                if not code_values:
                    return match.group(0)
                if len(code_values) == 1:
                    return f"{source_code_expression} = {sql_string_literal(code_values[0])}"
                return (
                    f"{source_code_expression} IN "
                    f"({', '.join(sql_string_literal(item) for item in code_values)})"
                )

            result = re.sub(
                rf'(?P<field>{field_expr})\s*=\s*(?P<value>\'(?:\'\'|[^\'])*\'|"(?:\"\"|[^"])*"|[-+]?\d+(?:\.\d+)?)',
                replace_equals,
                result,
                flags=re.IGNORECASE,
            )
    return result


def row_value_case_insensitive(row, field_name):
    if not isinstance(row, dict):
        return None
    field_name = (field_name or '').upper()
    for key, value in row.items():
        if str(key).upper() == field_name:
            return value
    return None


def normalize_dimension_key_value(value):
    text = str(value).strip()
    if text.endswith('.0') and re.fullmatch(r'-?\d+\.0', text):
        return text[:-2]
    return text


def normalize_dimension_query_rows(payload):
    if isinstance(payload, list):
        return payload
    if not isinstance(payload, dict):
        return []
    rows = payload.get('rows')
    if isinstance(rows, list):
        return rows
    raw = payload.get('raw')
    if isinstance(raw, dict) and isinstance(raw.get('rows'), list):
        return raw.get('rows')
    return []


def query_dimension_code_values(dimension_table, key_values):
    """从正式 ODR 维表查询 KEY 对应的 CODE，按输入 KEY 顺序返回去重 CODE。"""
    config = DIMENSION_KEY_CODE_TABLES.get((dimension_table or '').upper())
    if not config or not key_values:
        return []

    cache_key = (
        dimension_table.upper(),
        tuple(normalize_dimension_key_value(value) for value in key_values),
    )
    if cache_key in DIMENSION_CODE_VALUE_CACHE:
        return list(DIMENSION_CODE_VALUE_CACHE[cache_key])

    key_field = config['key_field']
    code_field = config['code_field']
    values_sql = ', '.join(sql_scalar_literal(value) for value in key_values)
    query_sql = (
        f"SELECT {key_field} AS {key_field.lower()}, {code_field} AS {code_field.lower()} "
        f"FROM {config['table_ref']} "
        f"WHERE {key_field} IN ({values_sql})"
    )

    try:
        rows = normalize_dimension_query_rows(fetch_metadata_rows(query_sql, db_config=CURRENT_DB_CONFIG))
    except Exception as e:
        print(f"  ⚠️  ODR 维表 {dimension_table} KEY 转 CODE 查询失败：{e}")
        rows = []

    code_by_key = {}
    for row in rows:
        key = row_value_case_insensitive(row, key_field)
        code = row_value_case_insensitive(row, code_field)
        if key is None or code in (None, ''):
            continue
        code_by_key[normalize_dimension_key_value(key)] = str(code)

    codes = []
    seen = set()
    missing_values = []
    for value in key_values:
        normalized_key = normalize_dimension_key_value(value)
        code = code_by_key.get(normalized_key)
        if code is None:
            missing_values.append(normalized_key)
            continue
        if code not in seen:
            seen.add(code)
            codes.append(code)

    if missing_values:
        raise ValueError(
            f"维表编码映射失败：{dimension_table}.{key_field} "
            f"缺少 KEY {', '.join(missing_values)} 对应的 {code_field}，禁止猜测生成。"
        )

    DIMENSION_CODE_VALUE_CACHE[cache_key] = list(codes)
    return codes


def parse_simple_equality_operands(condition):
    """解析简单 A = B 条件，排除 >=/<=/<>/!=。"""
    if not condition or re.search(r'<>|!=|>=|<=', condition):
        return None
    match = re.match(r'^\s*(?P<left>.+?)\s*=\s*(?P<right>.+?)\s*$', condition, re.DOTALL)
    if not match:
        return None
    return (
        strip_balanced_outer_parentheses(match.group('left').strip()),
        strip_balanced_outer_parentheses(match.group('right').strip()),
    )


def parse_simple_qualified_field(expression):
    expression = strip_balanced_outer_parentheses((expression or '').strip())
    match = re.match(
        r'^\s*([A-Z_][A-Z0-9_]*)\.([A-Z_][A-Z0-9_]*)\s*$',
        expression,
        re.IGNORECASE,
    )
    if not match:
        return None
    return match.group(1).upper(), match.group(2).upper()


def is_dimension_code_field(expression, dimension_qualifiers, code_field):
    qualified = parse_simple_qualified_field(expression)
    if not qualified:
        return False
    qualifier, field = qualified
    return qualifier in dimension_qualifiers and field == (code_field or '').upper()


def project_qualified_field_to_base_expression(qualifier, field, source_sql, initial_alias_to_table=None):
    """把 source_sql 中的简单 qualifier.field 逐级展开到真实来源表字段。"""
    qualifier = (qualifier or '').upper()
    field = (field or '').upper()
    if not qualifier or not field or not source_sql:
        return ''

    alias_to_table = initial_alias_to_table or {}
    current_table = alias_to_table.get(qualifier, qualifier).upper()
    result = f"{current_table}.{field}"
    projection_maps = extract_insert_projection_maps(source_sql)

    for _ in range(8):
        qualified = parse_simple_qualified_field(result)
        if not qualified:
            return ''
        current_table, current_field = qualified
        matched = False
        for projection in projection_maps:
            if projection.get('target_table', '').upper() != current_table:
                continue
            source_expr = projection.get('expression_map', {}).get(current_field)
            if not source_expr:
                return ''
            result = strip_balanced_outer_parentheses(source_expr.strip())
            matched = True
            break
        if not matched:
            break

    qualified = parse_simple_qualified_field(result)
    if not qualified:
        return ''
    return f"{qualified[0]}.{qualified[1]}"


def find_dimension_code_source_expression(upstream_table, upstream_source_sql, dimension_table, code_field):
    """从 DWS source_sql 的 DIM JOIN 中找出对应上游 CODE 字段，并展开到 HDW 源表。"""
    if not upstream_source_sql or not dimension_table or not code_field:
        return ''

    cleaned_source_sql = strip_sql_line_comments(upstream_source_sql)
    source_select = extract_select_from_insert_target(cleaned_source_sql, upstream_table)
    span = find_select_clause_span(source_select)
    if not source_select or not span:
        return ''

    alias_to_table, _table_to_alias = extract_table_alias_map(source_select)
    dimension_table = dimension_table.upper()
    dimension_qualifiers = {
        alias
        for alias, table in alias_to_table.items()
        if table == dimension_table
    }
    dimension_qualifiers.add(dimension_table)

    for start, end in iter_top_level_join_spans(source_select, span[1]):
        join_sql = source_select[start:end]
        on_start = find_top_level_keyword(join_sql, 0, (r'\bON\b',))
        if on_start == -1:
            continue
        on_sql = join_sql[on_start + len('ON'):]
        for join_condition in split_top_level_and_conditions(on_sql):
            operands = parse_simple_equality_operands(join_condition)
            if not operands:
                continue
            left, right = operands
            if is_dimension_code_field(left, dimension_qualifiers, code_field):
                source_side = right
            elif is_dimension_code_field(right, dimension_qualifiers, code_field):
                source_side = left
            else:
                continue
            source_field = parse_simple_qualified_field(source_side)
            if not source_field:
                continue
            projected = project_qualified_field_to_base_expression(
                source_field[0],
                source_field[1],
                cleaned_source_sql,
                initial_alias_to_table=alias_to_table,
            )
            if projected:
                return projected
    return ''


def project_dimension_key_filter_through_extract_sql(condition, upstream_table, upstream_source_sql):
    """把可证明的 DIM KEY 过滤转换为 HDW 源表 CODE 过滤。"""
    parsed = parse_dimension_key_filter_condition(condition)
    if not parsed:
        return condition

    dimension_table = parsed['dimension_table']
    config = DIMENSION_KEY_CODE_TABLES[dimension_table]
    source_code_expression = find_dimension_code_source_expression(
        upstream_table,
        upstream_source_sql,
        dimension_table,
        config['code_field'],
    )
    if not source_code_expression:
        return condition

    code_values = query_dimension_code_values(dimension_table, parsed['values'])
    if not code_values:
        return condition

    if parsed['operator'] == '=' and len(code_values) == 1:
        return f"{source_code_expression} = {sql_string_literal(code_values[0])}"
    return (
        f"{source_code_expression} IN "
        f"({', '.join(sql_string_literal(value) for value in code_values)})"
    )


def project_generated_layer_where_conditions(
    layer_sql,
    upstream_table,
    upstream_source_sql,
    upstream_alias=None,
    extract_logic=None,
    skip_query_time_filters=False,
    expand_temp_projections=True,
    include_nested_conditions=False,
    context_label='',
):
    """把已生成上一层 SQL 的 WHERE 条件通过该层 source_sql 投影到当前层。"""
    raw_conditions = extract_projectable_where_conditions_from_layer_sql(
        layer_sql,
        upstream_table,
        include_nested_conditions=include_nested_conditions,
    )
    top_level_condition_keys = {
        normalize_filter_condition_for_compare(condition)
        for condition in extract_top_level_where_conditions_from_select(layer_sql)
    }
    projected_conditions = []
    upstream_table = (upstream_table or '').upper()
    upstream_alias = (upstream_alias or upstream_table).upper()
    layer_select_sql = extract_select_from_source_sql(strip_sql_line_comments(layer_sql))
    alias_to_table, _table_to_alias = extract_table_alias_map(layer_select_sql)
    extract_logic = extract_logic or {}

    def source_sql_for_qualifier(qualifier):
        qualifier = (qualifier or '').upper()
        if qualifier == upstream_alias:
            return upstream_table, qualifier, upstream_source_sql, 'upstream'
        source_table = alias_to_table.get(qualifier, qualifier)
        if source_table == upstream_table:
            return source_table, qualifier, upstream_source_sql, 'upstream'
        mapping = extract_logic.get(source_table.upper(), {})
        source_sql = mapping.get('source_sql', '')
        if source_sql:
            return source_table, qualifier, source_sql, 'extract_logic'
        source_sql = known_view_source_sql(source_table)
        if source_sql:
            return source_table, qualifier, source_sql, 'builtin_view_definition'
        datafactory_table, datafactory_source_sql, _source_map = resolve_datafactory_source_sql_for_hdw_table(source_table)
        if datafactory_source_sql:
            return datafactory_table, qualifier, datafactory_source_sql, 'datafactory'
        return source_table, qualifier, '', ''

    def resolve_projectable_row_number_filter(condition):
        """识别 `派生别名.RN = 1`，返回派生 SELECT 中的窗口表达式。"""
        condition = strip_balanced_outer_parentheses((condition or '').strip())
        match = re.fullmatch(
            r'(?:([A-Z_][A-Z0-9_]*)\.([A-Z_][A-Z0-9_]*)\s*=\s*1|'
            r'1\s*=\s*([A-Z_][A-Z0-9_]*)\.([A-Z_][A-Z0-9_]*))',
            condition,
            re.IGNORECASE,
        )
        if not match:
            return ''
        qualifier = match.group(1) or match.group(3)
        field = match.group(2) or match.group(4)
        resolved = resolve_derived_field_expression(layer_sql, qualifier, field)
        if not resolved or not re.search(r'\bROW_NUMBER\s*\(\s*\)\s*OVER\s*\(', resolved, re.IGNORECASE):
            return ''
        return resolved

    for raw_condition in raw_conditions:
        raw_condition_key = normalize_filter_condition_for_compare(raw_condition)
        is_nested_condition = bool(top_level_condition_keys) and raw_condition_key not in top_level_condition_keys
        if contains_increment_filter_condition(raw_condition):
            continue
        if contains_query_scope_filter_condition(raw_condition):
            continue
        if skip_query_time_filters and contains_query_time_filter_placeholder(raw_condition):
            continue
        if is_current_batch_snapshot_max_condition(
            raw_condition,
            upstream_table,
            upstream_source_sql,
            upstream_alias,
        ):
            continue
        projected_row_number = resolve_projectable_row_number_filter(raw_condition)
        projected = projected_row_number or expand_derived_field_references(raw_condition, layer_sql)
        condition_qualifiers = extract_expression_qualifiers(projected)
        if not condition_qualifiers and projected == raw_condition:
            condition_qualifiers = extract_expression_qualifiers(raw_condition)
        projection_targets = condition_qualifiers or [upstream_alias]
        source_tables_used = []
        missing_sources = []
        missing_source_details = []

        for qualifier in projection_targets:
            source_table, source_alias, source_sql, source_origin = source_sql_for_qualifier(qualifier)
            source_tables_used.append((source_table, source_alias))
            if source_sql and source_table != upstream_table:
                exists_filter = build_correlated_exists_filter_for_missing_source(
                    layer_sql,
                    raw_condition,
                    upstream_table,
                    upstream_source_sql,
                    upstream_alias,
                    {
                        'source_table': source_table,
                        'source_alias': source_alias,
                        'source_sql': source_sql,
                    },
                )
                if exists_filter:
                    projected_conditions.append(exists_filter)
                    projected = ''
                    break
            if not source_sql:
                missing_sources.append(source_table)
                missing_source_details.append({
                    'source_table': source_table,
                    'source_alias': source_alias,
                    'source_sql': source_sql,
                })
                continue
            projected = project_expression_through_extract_sql(
                projected,
                source_table,
                source_sql,
                upstream_alias=source_alias,
                expand_temp_projections=expand_temp_projections,
            )
            projected = simplify_metric_case_conditions(projected)
            projected = simplify_redundant_expression_parentheses(projected)

        if not projected:
            continue
        if is_nested_condition and unprojected_unqualified_expression_fields(
            projected,
            upstream_table,
            upstream_source_sql,
        ):
            continue

        if is_unsafe_projected_query_time_filter(raw_condition, projected):
            if can_skip_ods_current_snapshot_time_filter(raw_condition, projected, context_label):
                continue
            label = f"{context_label} " if context_label else ''
            default_time_expression = query_time_filter_left_expression(projected) or projected
            raise UntraceableTimeFieldError(
                f"{label}生成失败："
                + format_untraceable_time_field_message(
                    raw_condition,
                    default_time_expression,
                    target_layer=context_label,
                )
            )

        if missing_sources:
            if len(missing_source_details) == 1:
                exists_filter = build_correlated_exists_filter_for_missing_source(
                    layer_sql,
                    raw_condition,
                    upstream_table,
                    upstream_source_sql,
                    upstream_alias,
                    missing_source_details[0],
                )
                if exists_filter:
                    projected_conditions.append(exists_filter)
                    continue
            label = f"{context_label} " if context_label else ''
            raise ValueError(
                f"{label}过滤条件字段映射失败：上一层 WHERE 条件引用的表 "
                f"{', '.join(ordered_unique_upper(missing_sources))} 缺少 source_sql，"
                f"无法投影到当前层字段，禁止猜测生成。条件：{raw_condition}"
            )

        projected = project_dimension_key_filter_through_extract_sql(
            projected,
            upstream_table,
            upstream_source_sql,
        )
        projected = project_dimension_key_expression_through_extract_sql(
            projected,
            upstream_table,
            upstream_source_sql,
        )
        unresolved_qualifiers = [
            qualifier
            for _source_table, qualifier in source_tables_used
            if expression_has_qualifier(projected, qualifier)
        ]
        if not projected or unresolved_qualifiers:
            label = f"{context_label} " if context_label else ''
            raise ValueError(
                f"{label}过滤条件字段映射失败：上一层 WHERE 条件未能完整投影到当前层字段，"
                f"禁止猜测生成。条件：{raw_condition}"
            )
        if projected_row_number:
            projected = f"{PROJECTED_ROW_NUMBER_FILTER_PREFIX}({projected}) = 1"
        projected_conditions.append(projected)
    return projected_conditions


def project_generated_layer_where_conditions_to_output_fields(
    layer_sql,
    upstream_table,
    upstream_alias=None,
    output_fields=None,
    output_alias=None,
):
    """把上一层主表 WHERE 条件改写为当前 CTE 最终输出字段过滤。"""
    raw_conditions = extract_projectable_where_conditions_from_layer_sql(layer_sql, upstream_table)
    upstream_table = (upstream_table or '').upper()
    upstream_alias = (upstream_alias or upstream_table).upper()
    valid_qualifiers = {qualifier for qualifier in (upstream_table, upstream_alias) if qualifier}
    output_fields = {field.upper() for field in (output_fields or []) if field}
    output_alias = (output_alias or '').upper()
    projected_conditions = []

    for raw_condition in raw_conditions:
        if contains_increment_filter_condition(raw_condition):
            continue
        if contains_query_scope_filter_condition(raw_condition):
            continue
        condition_qualifiers = set(extract_expression_qualifiers(raw_condition))
        if condition_qualifiers and not condition_qualifiers.issubset(valid_qualifiers):
            return None

        raw_fields = ordered_unique_upper(
            field
            for qualifier in valid_qualifiers
            for field in re.findall(
                rf'\b{re.escape(qualifier)}\.([A-Z_][A-Z0-9_]*)\b',
                raw_condition,
                re.IGNORECASE,
            )
        )
        if output_fields and (not raw_fields or not set(raw_fields).issubset(output_fields)):
            return None

        projected = raw_condition
        for qualifier in sorted(valid_qualifiers, key=len, reverse=True):
            projected = re.sub(
                rf'\b{re.escape(qualifier)}\.([A-Z_][A-Z0-9_]*)\b',
                lambda match: match.group(1).upper(),
                projected,
                flags=re.IGNORECASE,
            )
        projected = simplify_redundant_expression_parentheses(projected)
        if any(expression_has_qualifier(projected, qualifier) for qualifier in valid_qualifiers):
            return None
        if output_alias:
            for field in sorted(raw_fields, key=len, reverse=True):
                projected = re.sub(
                    rf'(?<![.@])\b{re.escape(field)}\b',
                    f'{output_alias}.{field}',
                    projected,
                    flags=re.IGNORECASE,
                )
        if projected:
            projected_conditions.append(projected)
    return projected_conditions


def project_expression_through_extract_sql(
    expression,
    upstream_table,
    upstream_source_sql,
    upstream_alias=None,
    expand_temp_projections=True,
):
    """把上一层字段表达式通过该层抽取 SQL 投影到下一层字段表达式。"""
    if not expression or not upstream_source_sql:
        return expression

    select_sql = extract_effective_select_from_source_sql(upstream_source_sql, upstream_table)
    expression_map = extract_select_expression_map(upstream_source_sql, upstream_table)
    alias_to_table, table_to_alias = extract_table_alias_map(select_sql)
    source_expression_map = {
        field: normalize_expression_aliases(source_expr, table_to_alias)
        for field, source_expr in qualify_single_source_unqualified_projection_fields(
            expression_map,
            select_sql,
        ).items()
    }

    upstream_table = (upstream_table or '').upper()
    upstream_alias = (upstream_alias or upstream_table).upper()
    valid_upstream_qualifiers = {qualifier for qualifier in (upstream_table, upstream_alias) if qualifier}

    def apply_projection_map(result, projection_map, qualifiers, allow_unqualified=True):
        replacements = {}

        def remember_replacement(source_expr):
            token = f"__PROJECTED_EXPR_{len(replacements)}__"
            replacements[token] = f"({source_expr})"
            return token

        for field, source_expr in sorted(projection_map.items(), key=lambda item: len(item[0]), reverse=True):
            if not source_expr:
                continue
            has_qualified_refs = any(
                re.search(rf'\b{re.escape(qualifier)}\.[A-Z_][A-Z0-9_]*\b', result, re.IGNORECASE)
                for qualifier in qualifiers
            )
            allow_unqualified_refs = allow_unqualified and (
                len(qualifiers) <= 1 or not has_qualified_refs
            )
            if re.match(r'^\s*(SUM|COUNT|AVG|MAX|MIN)\s*\(', source_expr, re.IGNORECASE):
                for qualifier in qualifiers:
                    result = re.sub(
                        rf'\b(SUM|COUNT|AVG|MAX|MIN)\s*\(\s*{re.escape(qualifier)}\.{re.escape(field)}\s*\)',
                        lambda _match, expr=source_expr: remember_replacement(expr),
                        result,
                        flags=re.IGNORECASE,
                    )
                if allow_unqualified_refs:
                    result = re.sub(
                        rf'\b(SUM|COUNT|AVG|MAX|MIN)\s*\(\s*{re.escape(field)}\s*\)',
                        lambda _match, expr=source_expr: remember_replacement(expr),
                        result,
                        flags=re.IGNORECASE,
                    )
            for qualifier in qualifiers:
                result = re.sub(
                    rf'\b{re.escape(qualifier)}\.{re.escape(field)}\b',
                    lambda _match, expr=source_expr: remember_replacement(expr),
                    result,
                    flags=re.IGNORECASE,
                )
            if allow_unqualified_refs:
                result = re.sub(
                    rf'(?<![.@])\b{re.escape(field)}\b',
                    lambda _match, expr=source_expr: remember_replacement(expr),
                    result,
                    flags=re.IGNORECASE,
                )

        for token, source_expr in replacements.items():
            result = result.replace(token, source_expr)
        return result

    result = apply_projection_map(expression, source_expression_map, valid_upstream_qualifiers)

    # 如果目标 INSERT 先写入中间临时表，再由最终目标表 SELECT 临时表字段，
    # 第一轮投影会得到 TEMP_DWS_x.FIELD。继续按临时表的 INSERT 定义展开到源表字段。
    if expand_temp_projections:
        projection_maps = extract_insert_projection_maps(upstream_source_sql)
        projection_aliases_by_table = {}
        for projection in projection_maps:
            alias_to_table, _table_to_alias = extract_table_alias_map(projection.get('select_sql', ''))
            for alias, table in alias_to_table.items():
                table_name = normalize_sql_identifier(table)
                alias_name = normalize_sql_identifier(alias)
                if table_name and alias_name and alias_name != table_name:
                    projection_aliases_by_table.setdefault(table_name, set()).add(alias_name)
        for _ in range(5):
            changed = False
            expanded_result = expand_derived_field_references(result, select_sql)
            if expanded_result != result:
                result = expanded_result
                changed = True
            for projection in projection_maps:
                target_table = projection['target_table']
                projection_qualifiers = {target_table}
                projection_qualifiers.update(projection_aliases_by_table.get(target_table, set()))
                if not any(expression_has_qualifier(result, qualifier) for qualifier in projection_qualifiers):
                    continue
                projection_select = projection.get('select_sql', '')
                projection_expression_map = qualify_single_source_unqualified_projection_fields(
                    projection['expression_map'],
                    projection_select,
                )
                next_result = apply_projection_map(
                    result,
                    projection_expression_map,
                    projection_qualifiers,
                    allow_unqualified=False,
                )
                if next_result != result:
                    result = next_result
                    changed = True
            if not changed:
                break
    return result


SQL_UNQUALIFIED_FIELD_KEYWORDS = {
    'ALL', 'AND', 'ANY', 'AS', 'ASC', 'BETWEEN', 'BIGINT', 'BOOLEAN', 'BY', 'CASE',
    'CAST', 'CHAR', 'CHARACTER', 'CURRENT_DATE', 'CURRENT_TIMESTAMP', 'DATE', 'DECIMAL',
    'CENTURY', 'DAY', 'DECADE', 'DOW', 'DOY', 'EPOCH', 'EXTRACT',
    'DESC', 'DISTINCT', 'DOUBLE', 'ELSE', 'END', 'EXISTS', 'FALSE', 'FILTER', 'FROM',
    'CROSS', 'FULL', 'GROUP', 'HAVING', 'HOUR', 'IN', 'INNER', 'INTEGER', 'INTERVAL', 'IS',
    'FIRST', 'JOIN', 'LAST', 'LEFT', 'LIKE', 'LIMIT', 'NOT', 'NULL', 'NULLS',
    'MILLENNIUM', 'MINUTE', 'MONTH', 'NUMERIC', 'ON', 'OR', 'ORDER',
    'OUTER', 'OVER', 'PARTITION', 'PRECISION', 'RANGE', 'RIGHT', 'ROWS', 'SELECT',
    'QUARTER', 'SECOND', 'SMALLINT', 'TEXT', 'THEN', 'TIME', 'TIMEZONE',
    'TIMEZONE_HOUR', 'TIMEZONE_MINUTE', 'TIMESTAMP', 'TRUE', 'VARCHAR', 'WEEK',
    'WHEN', 'WHERE', 'WITHIN', 'YEAR',
}


def extract_unqualified_field_identifiers(expression):
    """提取表达式里的裸字段标识符，跳过函数名、关键字、占位符和限定字段。"""
    masked = mask_sql_string_literals(expression or '')
    fields = []
    seen = set()
    for match in re.finditer(
        r'(?<![.@])\b([A-Z_][A-Z0-9_]*)\b(?!\s*\.)',
        masked,
        re.IGNORECASE,
    ):
        token = match.group(1).upper()
        if token in SQL_UNQUALIFIED_FIELD_KEYWORDS:
            continue
        after = masked[match.end():].lstrip()
        if after.startswith('('):
            continue
        before = masked[:match.start()].rstrip()
        if before.endswith('::'):
            continue
        if token not in seen:
            seen.add(token)
            fields.append(token)
    return fields


def unprojected_unqualified_expression_fields(expression, upstream_table, upstream_source_sql):
    """返回上一层裸字段中无法由当前 source_sql 输出映射证明的字段。"""
    fields = extract_unqualified_field_identifiers(expression)
    if not fields or not upstream_source_sql:
        return []

    select_sql = extract_effective_select_from_source_sql(upstream_source_sql, upstream_table)
    expression_map = extract_select_expression_map(upstream_source_sql, upstream_table)
    source_expression_map = qualify_single_source_unqualified_projection_fields(expression_map, select_sql)
    available_fields = {field.upper() for field in source_expression_map.keys()}
    return [field for field in fields if field not in available_fields]


def missing_projected_source_output_fields(expressions, source_table, source_sql, source_alias=None):
    """返回已投影表达式中引用但未由 source_sql 输出的来源表字段。"""
    if not expressions or not source_table or not source_sql:
        return []

    source_table = normalize_sql_identifier(source_table)
    source_alias = normalize_sql_identifier(source_alias or source_table)
    valid_qualifiers = {qualifier for qualifier in (source_table, source_alias) if qualifier}
    if not valid_qualifiers:
        return []

    expression_map = extract_select_expression_map(source_sql, source_table)
    available_fields = {field.upper() for field in expression_map.keys()}
    if not available_fields:
        return []

    missing = []
    for expression in expressions or []:
        for qualifier, field in extract_ordered_qualified_field_pairs(expression or ''):
            if qualifier.upper() in valid_qualifiers and field.upper() not in available_fields:
                missing.append(field.upper())
    return ordered_unique_upper(missing)


def expression_has_qualifier(expression, qualifier):
    """判断表达式是否仍引用指定表/别名限定名。"""
    if not expression or not qualifier:
        return False
    return bool(re.search(rf'\b{re.escape(qualifier)}\.[A-Z_][A-Z0-9_]*\b', expression, re.IGNORECASE))


def unwrap_single_sum_expression(expression):
    """如果表达式是顶层 SUM(x)，返回 x；允许 SUM(x)::type 这类外层类型后缀。"""
    if not expression:
        return None
    expression = strip_balanced_outer_parentheses(expression.strip())
    match = re.match(r'^\s*SUM\s*\(', expression, re.IGNORECASE)
    if not match:
        return None

    start = match.end()
    depth = 1
    quote = None
    i = start
    while i < len(expression):
        char = expression[i]
        if quote:
            if char == quote:
                if i + 1 < len(expression) and expression[i + 1] == quote:
                    i += 1
                else:
                    quote = None
        elif char in ("'", '"'):
            quote = char
        elif char == '(':
            depth += 1
        elif char == ')':
            depth -= 1
            if depth == 0:
                tail = expression[i + 1:].strip()
                if not tail or re.fullmatch(
                    r'::\s*[A-Z_][A-Z0-9_]*(?:\s+[A-Z_][A-Z0-9_]*)?(?:\s*\([^()]*\))?',
                    tail,
                    re.IGNORECASE,
                ):
                    return expression[start:i].strip()
                return None
        i += 1
    return None


def unwrap_single_aggregate_expression(expression, aggregate_names=None):
    """如果表达式是指定顶层聚合函数调用，返回函数名和参数。"""
    if not expression:
        return None, None
    aggregate_names = {str(name).upper() for name in (aggregate_names or {'COUNT', 'SUM', 'AVG', 'MIN', 'MAX'})}
    expression = strip_balanced_outer_parentheses(expression.strip())
    match = re.match(r'^\s*([A-Z_][A-Z0-9_]*)\s*\(', expression, re.IGNORECASE)
    if not match:
        return None, None
    function_name = match.group(1).upper()
    if function_name not in aggregate_names:
        return None, None

    start = match.end()
    depth = 1
    quote = None
    i = start
    while i < len(expression):
        char = expression[i]
        if quote:
            if char == quote:
                if i + 1 < len(expression) and expression[i + 1] == quote:
                    i += 1
                else:
                    quote = None
        elif char in ("'", '"'):
            quote = char
        elif char == '(':
            depth += 1
        elif char == ')':
            depth -= 1
            if depth == 0:
                tail = expression[i + 1:].strip()
                return (function_name, expression[start:i].strip()) if not tail else (None, None)
        i += 1
    return None, None


def is_single_count_distinct_expression(expression):
    """判断表达式是否是单一 COUNT(DISTINCT ...) 聚合。"""
    aggregate_name, aggregate_body = unwrap_single_aggregate_expression(expression, {'COUNT'})
    if aggregate_name != 'COUNT' or not aggregate_body:
        return False
    return bool(re.match(r'^\s*DISTINCT\b', aggregate_body, re.IGNORECASE))


def strip_balanced_outer_parentheses(expression):
    """去掉包住整个表达式的一层或多层外括号。"""
    result = (expression or '').strip()
    changed = True
    while changed and result.startswith('(') and result.endswith(')'):
        changed = False
        depth = 0
        quote = None
        balanced_to_end = False
        for index, char in enumerate(result):
            if quote:
                if char == quote:
                    if index + 1 < len(result) and result[index + 1] == quote:
                        continue
                    quote = None
            elif char in ("'", '"'):
                quote = char
            elif char == '(':
                depth += 1
            elif char == ')':
                depth -= 1
                if depth == 0:
                    balanced_to_end = index == len(result) - 1
                    break
        if balanced_to_end:
            result = result[1:-1].strip()
            changed = True
    return result


def find_sql_parenthesis_pairs(expression):
    pairs = []
    stack = []
    quote = None
    index = 0
    while index < len(expression):
        char = expression[index]
        if quote:
            if char == quote:
                if index + 1 < len(expression) and expression[index + 1] == quote:
                    index += 1
                else:
                    quote = None
        elif char in ("'", '"'):
            quote = char
        elif char == '(':
            stack.append(index)
        elif char == ')' and stack:
            pairs.append((stack.pop(), index))
        index += 1
    return pairs


def previous_non_space_index(text, index):
    pos = index - 1
    while pos >= 0 and text[pos].isspace():
        pos -= 1
    return pos


def next_non_space_index(text, index):
    pos = index + 1
    while pos < len(text) and text[pos].isspace():
        pos += 1
    return pos


def is_function_call_parenthesis(text, open_index):
    prev_index = previous_non_space_index(text, open_index)
    if prev_index < 0 or re.match(r'[A-Za-z0-9_`"]', text[prev_index]) is None:
        return False
    token_match = re.search(r'[A-Za-z_][A-Za-z0-9_]*\s*$', text[:open_index])
    token = token_match.group(0).strip().upper() if token_match else ''
    if token in {'DISTINCT', 'WHEN', 'THEN', 'ELSE', 'END', 'AND', 'OR', 'IN', 'IS', 'AS', 'ON', 'WHERE'}:
        return False
    return bool(token)


def is_in_list_parenthesis(text, open_index):
    """判断当前括号是否是 IN/NOT IN 的取值列表，列表括号不能删除。"""
    return bool(re.search(r'\b(?:NOT\s+)?IN\s*$', text[:open_index], re.IGNORECASE))


def is_whole_sql_function_call(expression):
    text = expression.strip()
    match = re.match(r'^[A-Za-z_][A-Za-z0-9_]*\s*\(', text)
    if not match:
        return False
    open_index = text.find('(', match.start())
    depth = 0
    quote = None
    for index in range(open_index, len(text)):
        char = text[index]
        if quote:
            if char == quote:
                if index + 1 < len(text) and text[index + 1] == quote:
                    continue
                quote = None
        elif char in ("'", '"'):
            quote = char
        elif char == '(':
            depth += 1
        elif char == ')':
            depth -= 1
            if depth == 0:
                return index == len(text) - 1
    return False


def is_simple_sql_atom(expression):
    text = strip_balanced_outer_parentheses((expression or '').strip())
    if not text:
        return False
    identifier = r'(?:`[^`]+`|"[^"]+"|[A-Za-z_][A-Za-z0-9_$]*|@[A-Za-z_][A-Za-z0-9_$]*)'
    qualified_identifier = rf'{identifier}(?:\s*\.\s*{identifier})*'
    if re.match(rf'^{qualified_identifier}$', text, re.IGNORECASE):
        return True
    if re.match(r"^(?:NULL|\d+(?:\.\d+)?|'(?:''|[^'])*')$", text, re.IGNORECASE):
        return True
    if re.match(r'^CASE\b.*\bEND$', text, re.IGNORECASE | re.DOTALL):
        return True
    return is_whole_sql_function_call(text)


def simplify_redundant_expression_parentheses(expression):
    """只去掉不会改变表达式含义的冗余括号。

    保留函数调用本身的括号，以及包含顶层 AND/OR、算术或比较关系的分组括号；
    去掉字段、字面量、CAST/函数、CASE 等完整表达式外的重复括号。
    """
    result = strip_balanced_outer_parentheses(expression)
    for _ in range(100):
        changed = False
        for open_index, close_index in find_sql_parenthesis_pairs(result):
            if is_function_call_parenthesis(result, open_index):
                continue
            if is_in_list_parenthesis(result, open_index):
                continue
            next_index = next_non_space_index(result, close_index)
            if next_index + 1 < len(result) and result[next_index:next_index + 2] == '::':
                continue
            inner = result[open_index + 1:close_index].strip()
            if not is_simple_sql_atom(inner):
                continue
            prefix = result[:open_index]
            if re.search(r'\bDISTINCT$', prefix.rstrip(), re.IGNORECASE) and not prefix.endswith((' ', '\t', '\n')):
                prefix = f"{prefix} "
            result = f"{prefix}{inner}{result[close_index + 1:]}"
            changed = True
            break
        if not changed:
            break
    return result


def extract_dws_where_conditions_from_ads_select(select_sql, source_alias, target_alias, time_field):
    """从 ADS source_sql 的 WHERE 子句提取可复用的 DWS 层过滤条件。"""
    if not select_sql:
        return []

    where_match = re.search(
        r'\bWHERE\b(.*?)(?:\bGROUP\s+BY\b|\bORDER\s+BY\b|\bHAVING\b|;|$)',
        select_sql,
        re.IGNORECASE | re.DOTALL,
    )
    if not where_match:
        return []

    conditions = []
    for raw_condition in re.split(r'\bAND\b', where_match.group(1), flags=re.IGNORECASE):
        condition = raw_condition.strip()
        if not condition:
            continue
        condition = condition.rstrip(';')
        condition = normalize_table_alias(condition, source_alias, target_alias)
        condition_upper = condition.upper()
        # 增量条件在校验 SQL 中统一由 @kssj/@jssj 时间范围替代。
        if '@INCREMENTTIME' in condition_upper:
            continue
        if time_field and re.search(rf'\b{re.escape(target_alias)}\.{re.escape(time_field)}\b', condition, re.IGNORECASE):
            continue
        conditions.append(condition)
    return conditions


def ordered_unique_upper(values):
    """按首次出现顺序去重并转成大写表名。"""
    result = []
    seen = set()
    for value in values:
        if value is None:
            continue
        item = str(value).strip().upper()
        if not item or item in seen:
            continue
        seen.add(item)
        result.append(item)
    return result


def ordered_unique(values):
    """按首次出现顺序去重，保留原始大小写。"""
    result = []
    seen = set()
    for value in values:
        if value is None:
            continue
        item = str(value).strip()
        key = item.upper()
        if not item or key in seen:
            continue
        seen.add(key)
        result.append(item)
    return result


def extract_source_tables_from_sql(source_sql):
    """从 SQL 的 FROM/JOIN 子句中提取所有源表名，保持首次出现顺序。"""
    if not source_sql:
        return []

    select_sql = extract_select_from_source_sql(source_sql)
    if not select_sql:
        return []

    tables = []
    for pattern in (
        r'\bFROM\s+(?:@?\w+\.)?([A-Z][A-Z0-9_]*)\b',
        r'\bJOIN\s+(?:@?\w+\.)?([A-Z][A-Z0-9_]*)\b',
    ):
        tables.extend(re.findall(pattern, select_sql, re.IGNORECASE))
    return ordered_unique_upper(tables)


def filter_tables_by_layer(tables, extract_logic, layer_name, fallback_prefixes):
    """根据抽取逻辑的 line_flag_name 和表名前缀筛选指定层表。"""
    filtered = []
    for table in tables:
        mapping = extract_logic.get(table, {}) if extract_logic else {}
        line_flag = str(mapping.get('line_flag_name', '')).lower()
        if line_flag == layer_name or table.startswith(fallback_prefixes):
            filtered.append(table)
    return ordered_unique_upper(filtered)


def extract_hdw_tables_from_source_sql(source_sql, extract_logic=None, dws_table=None):
    """从source_sql中提取所有HDW层的表名
    新版逻辑：优先根据DWS表的field_mapping提取源表名，其次根据line_flag_name字段判断
    如果未提供抽取逻辑则回退到表前缀判断
    返回格式：表名列表（如 ['OUTP_REGISTER', 'OUTP_ENCOUNTER']）
    """
    if not source_sql:
        return []
    
    import re
    
    # 提取SELECT部分
    select_sql = extract_select_from_source_sql(source_sql)
    if not select_sql:
        return []
    
    # 查找FROM子句和JOIN子句中的所有表名（不限制前缀）
    # 匹配模式：FROM table_name 或 JOIN table_name
    # 支持带模式名的表名（如 ODR60.OUTP_REGISTER 或 @HDW_SCHEMA.OUTP_REGISTER）
    
    all_tables = []
    schema_hdw_tables = []
    
    # 匹配 FROM 后的表名 - 匹配任意表名
    from_pattern = r'\bFROM\s+(?:@?\w+\.)?([A-Z][A-Z0-9_]*)\b'
    from_matches = re.findall(from_pattern, select_sql, re.IGNORECASE)
    all_tables.extend(from_matches)
    
    # 匹配 JOIN 后的表名
    join_pattern = r'\bJOIN\s+(?:@?\w+\.)?([A-Z][A-Z0-9_]*)\b'
    join_matches = re.findall(join_pattern, select_sql, re.IGNORECASE)
    all_tables.extend(join_matches)

    # 明确使用 @HDW_SCHEMA 的表就是 HDW 依赖，即使表名前缀不是传统 INP_/OUTP_ 等。
    for pattern in (
        r'\bFROM\s+@HDW_SCHEMA\.([A-Z][A-Z0-9_]*)\b',
        r'\bJOIN\s+@HDW_SCHEMA\.([A-Z][A-Z0-9_]*)\b',
    ):
        schema_hdw_tables.extend(re.findall(pattern, select_sql, re.IGNORECASE))
    schema_hdw_table_set = {table.upper() for table in schema_hdw_tables}
    
    # 去重并保持顺序
    seen = set()
    unique_tables = []
    for table in all_tables:
        table_upper = table.upper()
        if table_upper not in seen:
            seen.add(table_upper)
            unique_tables.append(table_upper)

    # 如果没有提供抽取逻辑，使用旧的前缀判断逻辑
    if extract_logic is None:
        hdw_tables = []
        for table in unique_tables:
            if table.startswith(('MAHP_', 'INP_', 'OUTP_', 'DICT_', 'HDW_')):
                hdw_tables.append(table)
        return hdw_tables
    
    # 策略1：如果提供了DWS表名，优先从field_mapping中提取源表名
    if dws_table:
        dws_mapping = extract_logic.get(dws_table.upper())
        if dws_mapping:
            field_mapping = dws_mapping.get('field_mapping', {})
            # 从field_mapping的值中提取源表名
            source_tables = set()
            for value in field_mapping.values():
                # 值格式如 "MEDTECH_RIS_REPORT.AGE AGE" 或 "表名.字段名 别名"
                parts = value.strip().split('.')
                if len(parts) >= 2:
                    # 提取表名，去除可能的模式前缀
                    table_name = parts[0].strip()
                    # 如果有模式前缀如 ODR60.TABLE，取最后一部分
                    if '.' in table_name:
                        table_name = table_name.split('.')[-1]
                    source_tables.add(table_name.upper())
            
            # 检查这些源表名是否在unique_tables中
            hdw_tables_from_mapping = []
            for table in unique_tables:
                if table in source_tables:
                    hdw_tables_from_mapping.append(table)
            
            if hdw_tables_from_mapping:
                return hdw_tables_from_mapping
    
    # 策略2：根据抽取逻辑中的line_flag_name过滤HDW层表
    hdw_tables = []
    for table in unique_tables:
        mapping = extract_logic.get(table)
        if mapping:
            line_flag_name = mapping.get('line_flag_name', '').lower()
            if line_flag_name == 'hdw' or table in schema_hdw_table_set:
                hdw_tables.append(table)
        else:
            # 如果表不在抽取逻辑中，根据表前缀判断（兼容性处理）
            if table in schema_hdw_table_set or table.startswith(('MAHP_', 'INP_', 'OUTP_', 'DICT_', 'HDW_')):
                hdw_tables.append(table)
    
    return hdw_tables


def find_ads_table_for_indicator(indicator):
    """从原子指标信息中识别 ADS 事实表。"""
    fact_table = indicator.get('fact_table') or indicator.get('ADS表') or ''
    if fact_table:
        return str(fact_table).strip().upper()

    sql_middle = indicator.get('sql_middle') or indicator.get('指标计算sql（sql_middle）') or ''
    return extract_source_table_from_select(sql_middle)


def find_dws_tables_for_ads(ads_table, extract_logic):
    """根据 ADS 表抽取逻辑识别直接依赖的 DWS 表。"""
    if not ads_table:
        return []
    ads_mapping = extract_logic.get(ads_table.upper(), {})
    source_sql = ads_mapping.get('source_sql', '')
    tables = extract_source_tables_from_sql(source_sql)
    return filter_tables_by_layer(tables, extract_logic, 'dws', ('DWS_',))


def find_hdw_tables_for_dws_tables(dws_tables, extract_logic):
    """根据每个 DWS 表抽取逻辑识别 HDW 表，汇总去重。"""
    hdw_tables = []
    for dws_table in dws_tables:
        dws_mapping = extract_logic.get(dws_table.upper(), {})
        dws_source_sql = dws_mapping.get('source_sql', '')
        hdw_tables.extend(
            extract_hdw_tables_from_source_sql(
                dws_source_sql,
                extract_logic=extract_logic,
                dws_table=dws_table,
            )
        )
    return ordered_unique_upper(hdw_tables)


def find_hdw_tables_for_dws_table(dws_table, extract_logic):
    """根据单个 DWS 表抽取逻辑识别其 HDW 表。"""
    dws_mapping = extract_logic.get(dws_table.upper(), {})
    dws_source_sql = dws_mapping.get('source_sql', '')
    return ordered_unique_upper(
        extract_hdw_tables_from_source_sql(
            dws_source_sql,
            extract_logic=extract_logic,
            dws_table=dws_table,
        )
    )


def parse_datafactory_old_job_ods_dependency_map(markdown_text):
    """从内置 DataFactory SQL 提取器的 Markdown 中解析目标表到 ODS 来源表。"""
    if not markdown_text:
        return {}

    result = {}
    heading_pattern = re.compile(r'^##\s+子作业\s+\d+\s+\(\s*\S+?\s*-\s*([^)]+?)\s*\)\s*$', re.MULTILINE)
    matches = list(heading_pattern.finditer(markdown_text))
    for index, match in enumerate(matches):
        target_table = normalize_datafactory_child_job_table_name(match.group(1))
        if not target_table:
            continue
        section_start = match.end()
        section_end = matches[index + 1].start() if index + 1 < len(matches) else len(markdown_text)
        section = markdown_text[section_start:section_end]
        ods_tables = extract_schema_aware_ods_table_refs(section)
        if ods_tables:
            for alias in extract_datafactory_markdown_target_tables(section, section, target_table):
                existing = result.get(alias, [])
                result[alias] = ordered_unique_upper(existing + ods_tables)
    return result


def normalize_ods_table_ref(schema, table):
    """规范化 ODS 层可执行来源表引用，不再限制物理来源命名前缀。"""
    schema_upper = normalize_sql_identifier(schema)
    table_upper = normalize_sql_identifier(table)
    if not table_upper:
        return ''
    if is_temp_table_ref(schema_upper, table_upper):
        return ''
    if schema_upper == 'ODS':
        return table_upper
    if schema_upper:
        return f"{schema_upper}.{table_upper}"
    return table_upper


def extract_schema_aware_ods_table_refs(sql_text):
    """提取 ODS 层可执行来源表；旧 DF 来源不再限制 ods/ods_* 或 WN_* 命名。"""
    refs = []
    text = sql_text or ''
    matches = []
    for match in re.finditer(
        r'\b(ods(?:_[A-Z0-9_]+)?)\.([A-Z_][A-Z0-9_]*)\b',
        text,
        re.IGNORECASE,
    ):
        schema, table = match.group(1), match.group(2)
        ref = normalize_ods_table_ref(schema, table)
        if ref:
            matches.append((match.start(), ref))
    for match in re.finditer(
        r'\b(?:FROM|JOIN)\s+(?:(?:[`"]?([A-Z_][A-Z0-9_]*)[`"]?)\s*\.\s*)?[`"]?(WN_[A-Z0-9_]*)[`"]?\b',
        text,
        re.IGNORECASE,
    ):
        schema, table = match.group(1) or '', match.group(2)
        ref = normalize_ods_table_ref(schema, table)
        if ref:
            matches.append((match.start(), ref))
    for match in re.finditer(
        r'\b(?:FROM|JOIN)\s+(?:(?:[`"]?([A-Z_][A-Z0-9_]*)[`"]?)\s*\.\s*)?[`"]?([A-Z_][A-Z0-9_]*)[`"]?\b',
        text,
        re.IGNORECASE,
    ):
        schema, table = match.group(1) or '', match.group(2)
        ref = normalize_ods_table_ref(schema, table)
        if ref:
            matches.append((match.start(), ref))
    for _start, ref in sorted(matches, key=lambda item: item[0]):
        refs.append(ref)
    return ordered_unique_upper(refs)


def explicit_non_executable_test_ods_refs(sql_text):
    """识别当前 HDW/ODS 测试库明确不可执行的旧系统 schema 来源。"""
    refs = []
    text = sql_text or ''
    for match in re.finditer(
        r'\b(?:FROM|JOIN)\s+(?:(?:[`"]?([A-Z_][A-Z0-9_]*)[`"]?)\s*\.\s*)?[`"]?([A-Z_][A-Z0-9_]*)[`"]?\b',
        text,
        re.IGNORECASE,
    ):
        schema, table = normalize_sql_identifier(match.group(1) or ''), normalize_sql_identifier(match.group(2))
        if schema in NON_EXECUTABLE_TEST_ODS_SCHEMAS:
            refs.append(f"{schema}.{table}")
    return ordered_unique_upper(refs)


def normalize_datafactory_target_table_name(target_table):
    target_table = str(target_table or '').strip().strip('"').strip('`').upper()
    if '.' in target_table:
        target_table = target_table.split('.')[-1].strip().strip('"').strip('`').upper()
    return target_table


def datafactory_target_table_aliases(target_table):
    """返回旧 DataFactory 子作业目标表及可证明的别名。"""
    target_table = normalize_datafactory_target_table_name(target_table)
    if not target_table:
        return []
    aliases = [target_table]
    for proven_table, datafactory_tables in PROVEN_DATAFACTORY_HDW_TABLE_ALIASES.items():
        if target_table == proven_table:
            aliases.extend(datafactory_tables)
        if target_table in datafactory_tables:
            aliases.append(proven_table)
    suffix_match = re.match(r'^(.+)_\d+$', target_table)
    if suffix_match:
        aliases.append(suffix_match.group(1))
    return ordered_unique_upper(aliases)


def strip_sql_comments_for_target_tables(sql_text):
    sql_text = re.sub(r'/\*.*?\*/', '', sql_text or '', flags=re.DOTALL)
    return re.sub(r'--.*?$', '', sql_text, flags=re.MULTILINE)


def is_datafactory_annotation_continuation(line):
    """判断旧 DataFactory Markdown 中被格式化断开的注释续行。"""
    stripped = (line or '').strip()
    if not stripped:
        return False
    commentless = strip_sql_line_comments(stripped).strip()
    if commentless:
        stripped = commentless
    if re.match(
        r'^(SELECT|INSERT|UPDATE|DELETE|CREATE|DROP|TRUNCATE|WITH|FROM|JOIN|LEFT|RIGHT|INNER|FULL|WHERE|ON|AND|OR|GROUP|ORDER|HAVING|UNION|CASE|WHEN|THEN|ELSE|END|CAST|COALESCE|NULL|NOW|CURRENT_)\b',
        stripped,
        re.IGNORECASE,
    ):
        return False
    if re.match(r'^[A-Z_][A-Z0-9_]*\s*(?:[,)]|AS\b|\()', stripped):
        return False
    if re.search(r'[\u4e00-\u9fff∈；]', stripped):
        return not re.search(r'\bAS\s+[A-Z_][A-Z0-9_]*\b', stripped, re.IGNORECASE)
    if re.match(r'^[a-z][a-z0-9_ /()<>={}\-]*[,;]?$', stripped):
        return True
    return False


def strip_sql_quoted_text(line):
    """遮蔽字面量和块注释，用于识别裸露的中文说明文本。"""
    text = re.sub(r'/\*.*?\*/', '', line or '', flags=re.DOTALL)
    text = re.sub(
        r'\$([A-Z_][A-Z0-9_]*)\$.*?\$\1\$|\$\$.*?\$\$',
        '',
        text,
        flags=re.IGNORECASE | re.DOTALL,
    )
    text = re.sub(r"'(?:''|[^'])*'", '', text)
    text = re.sub(r'"(?:""|[^"])*"', '', text)
    text = re.sub(r'`[^`]*`', '', text)
    return text


def sql_literal_state_after_line(line, state=None):
    """扫描一行 SQL 后的跨行字面量状态，供 Markdown 注释清洗使用。"""
    kind, marker = state or ('', '')
    text = line or ''
    index = 0
    while index < len(text):
        char = text[index]
        if kind == 'single':
            if char == '\\' and index + 1 < len(text):
                index += 2
                continue
            if char == "'":
                if index + 1 < len(text) and text[index + 1] == "'":
                    index += 2
                    continue
                kind, marker = '', ''
            index += 1
            continue
        if kind == 'double':
            if char == '"':
                if index + 1 < len(text) and text[index + 1] == '"':
                    index += 2
                    continue
                kind, marker = '', ''
            index += 1
            continue
        if kind == 'backtick':
            if char == '`':
                kind, marker = '', ''
            index += 1
            continue
        if kind == 'dollar':
            if text.startswith(marker, index):
                index += len(marker)
                kind, marker = '', ''
            else:
                index += 1
            continue
        if kind == 'block_comment':
            if text.startswith('*/', index):
                index += 2
                kind, marker = '', ''
            else:
                index += 1
            continue

        if text.startswith('--', index):
            break
        if text.startswith('/*', index):
            kind, marker = 'block_comment', ''
            index += 2
            continue
        if char == "'":
            kind, marker = 'single', ''
            index += 1
            continue
        if char == '"':
            kind, marker = 'double', ''
            index += 1
            continue
        if char == '`':
            kind, marker = 'backtick', ''
            index += 1
            continue
        dollar_match = re.match(r'\$[A-Z_][A-Z0-9_]*\$|\$\$', text[index:], re.IGNORECASE)
        if dollar_match:
            kind, marker = 'dollar', dollar_match.group(0)
            index += len(marker)
            continue
        index += 1
    return (kind, marker) if kind else None


def canonicalize_regex_repetition_bounds(regex_text):
    """只收敛正则字面量中未转义、非字符类的 `{min, whitespace max}`。"""
    result = []
    in_character_class = False
    index = 0
    while index < len(regex_text or ''):
        char = regex_text[index]
        if char == '\\' and index + 1 < len(regex_text):
            result.append(regex_text[index:index + 2])
            index += 2
            continue
        if char == '[':
            in_character_class = True
        elif char == ']':
            in_character_class = False
        if char == '{' and not in_character_class:
            match = re.match(r'\{(\d+)\s*,\s*(\d+)\}', regex_text[index:])
            if match:
                result.append(f"{{{match.group(1)},{match.group(2)}}}")
                index += match.end()
                continue
        result.append(char)
        index += 1
    return ''.join(result)


def regex_pattern_literal_prefix(sql_prefix):
    """判断紧随其后的单引号是否是可证明的 SQL 正则模式参数。"""
    tail = (sql_prefix or '')[-8192:]
    return bool(
        re.search(r'\bSUBSTRING\s*\([\s\S]*\bFROM\s*$', tail, re.IGNORECASE)
        or re.search(r'(?:!~\*|!~|~\*)\s*$', tail, re.IGNORECASE)
        or re.search(r'(?<![!~])~\s*$', tail, re.IGNORECASE)
    )


def canonicalize_datafactory_multiline_regex_quantifiers(sql_text):
    """在已识别的 SUBSTRING 正则字面量中修复格式化断开的重复量词。"""
    result = []
    kind, marker = '', ''
    text = sql_text or ''
    index = 0
    while index < len(text):
        char = text[index]
        if kind == 'double':
            result.append(char)
            if char == '"':
                if index + 1 < len(text) and text[index + 1] == '"':
                    result.append(text[index + 1])
                    index += 2
                    continue
                kind, marker = '', ''
            index += 1
            continue
        if kind == 'backtick':
            result.append(char)
            if char == '`':
                kind, marker = '', ''
            index += 1
            continue
        if kind == 'dollar':
            if text.startswith(marker, index):
                result.append(marker)
                index += len(marker)
                kind, marker = '', ''
            else:
                result.append(char)
                index += 1
            continue
        if kind == 'block_comment':
            if text.startswith('*/', index):
                result.append('*/')
                index += 2
                kind, marker = '', ''
            else:
                result.append(char)
                index += 1
            continue
        if text.startswith('--', index):
            newline = text.find('\n', index)
            if newline == -1:
                result.append(text[index:])
                break
            result.append(text[index:newline + 1])
            index = newline + 1
            continue
        if text.startswith('/*', index):
            result.append('/*')
            kind, marker = 'block_comment', ''
            index += 2
            continue
        if char == "'":
            is_regex_literal = regex_pattern_literal_prefix(''.join(result))
            literal = []
            cursor = index + 1
            while cursor < len(text):
                current = text[cursor]
                if current == '\\' and cursor + 1 < len(text):
                    literal.append(text[cursor:cursor + 2])
                    cursor += 2
                    continue
                if current == "'":
                    if cursor + 1 < len(text) and text[cursor + 1] == "'":
                        literal.append("''")
                        cursor += 2
                        continue
                    break
                literal.append(current)
                cursor += 1
            if cursor >= len(text):
                result.append(text[index:])
                break
            literal_text = ''.join(literal)
            if is_regex_literal:
                literal_text = canonicalize_regex_repetition_bounds(literal_text)
            result.append("'" + literal_text + "'")
            index = cursor + 1
            continue
        if char == '"':
            result.append(char)
            kind, marker = 'double', ''
            index += 1
            continue
        if char == '`':
            result.append(char)
            kind, marker = 'backtick', ''
            index += 1
            continue
        dollar_match = re.match(r'\$[A-Z_][A-Z0-9_]*\$|\$\$', text[index:], re.IGNORECASE)
        if dollar_match:
            marker = dollar_match.group(0)
            result.append(marker)
            kind = 'dollar'
            index += len(marker)
            continue
        result.append(char)
        index += 1
    return ''.join(result)


def is_datafactory_non_sql_annotation_line(line):
    """判断混入 SQL 代码块的说明行；保留引号内中文值。"""
    stripped = (line or '').strip()
    if not stripped or stripped.startswith('--'):
        return False
    commentless = strip_sql_line_comments(stripped).strip()
    if commentless:
        stripped = commentless
    unquoted = strip_sql_quoted_text(stripped)
    return bool(re.search(r'[\u4e00-\u9fff，；、]', unquoted))


def previous_non_comment_sql_line(lines):
    for previous in reversed(lines):
        stripped = (previous or '').strip()
        if stripped and not stripped.startswith('--'):
            return stripped
    return ''


def next_nonempty_line(lines, start_index):
    for line in lines[start_index:]:
        stripped = (line or '').strip()
        if stripped:
            return stripped
    return ''


def sql_parenthesis_delta_ignoring_literals(sql_text):
    """计算 SQL 片段括号净增量，忽略字符串和引用标识符内容。"""
    text = sql_text or ''
    delta = 0
    quote = None
    i = 0
    while i < len(text):
        char = text[i]
        if quote:
            if char == quote:
                if i + 1 < len(text) and text[i + 1] == quote:
                    i += 1
                else:
                    quote = None
        elif char in ("'", '"', '`'):
            quote = char
        elif char == '(':
            delta += 1
        elif char == ')':
            delta -= 1
        i += 1
    return delta


def starts_commented_sql_expression(line):
    """识别被整行注释掉、且后面可能残留续行的 SQL 表达式头。"""
    stripped = (line or '').strip()
    if not stripped.startswith('--'):
        return 0
    body = stripped[2:].strip()
    if not body:
        return 0
    delta = sql_parenthesis_delta_ignoring_literals(body)
    if delta <= 0:
        return 0
    if not re.search(r'\b[A-Z_][A-Z0-9_]*\s*\(', body, re.IGNORECASE):
        return 0
    return delta


def strip_datafactory_annotation_continuation_lines(sql_text):
    """删除旧 DataFactory SQL 注释换行产生的非 SQL 续行。"""
    lines = []
    previous_full_line_comment = False
    commented_sql_expression_depth = 0
    literal_state = None
    raw_lines = (sql_text or '').splitlines()
    for index, line in enumerate(raw_lines):
        stripped = line.strip()
        line_starts_in_literal = literal_state is not None
        next_literal_state = sql_literal_state_after_line(line, literal_state)
        if line_starts_in_literal or next_literal_state is not None:
            lines.append(line)
            literal_state = next_literal_state
            previous_full_line_comment = False
            continue
        if commented_sql_expression_depth > 0:
            scan_line = stripped[2:].strip() if stripped.startswith('--') else stripped
            commented_sql_expression_depth += sql_parenthesis_delta_ignoring_literals(scan_line)
            if commented_sql_expression_depth <= 0:
                commented_sql_expression_depth = 0
            previous_full_line_comment = False
            literal_state = next_literal_state
            continue
        if stripped.startswith('--'):
            previous_full_line_comment = True
            commented_sql_expression_depth = starts_commented_sql_expression(stripped)
            lines.append(line)
            literal_state = next_literal_state
            continue
        if is_datafactory_non_sql_annotation_line(stripped):
            if re.match(r'^WHEN\b', stripped, re.IGNORECASE):
                while lines and not lines[-1].strip():
                    lines.pop()
                if lines and lines[-1].strip().upper() == 'CASE':
                    lines.pop()
            previous_full_line_comment = False
            literal_state = next_literal_state
            continue
        if (
            previous_full_line_comment
            and stripped.upper() == 'JOIN'
            and previous_non_comment_sql_line(lines).rstrip().endswith(',')
            and next_nonempty_line(raw_lines, index + 1).startswith('(')
        ):
            previous_full_line_comment = False
            literal_state = next_literal_state
            continue
        if previous_full_line_comment and is_datafactory_annotation_continuation(stripped):
            continue
        previous_full_line_comment = False
        lines.append(line)
        literal_state = next_literal_state
    return canonicalize_datafactory_multiline_regex_quantifiers('\n'.join(lines))


def normalize_datafactory_target_table_ref(schema, table):
    schema = str(schema or '').strip().strip('"').strip('`').upper()
    table = str(table or '').strip().strip('"').strip('`').upper()
    if not table:
        return ''
    if schema in {'TMP', 'TEMP'} or table.startswith(('TMP_', 'TEMP_')):
        return ''
    return f'{schema}.{table}' if schema else table


def extract_datafactory_target_tables_from_sql(sql_text):
    """从旧 DataFactory SQL 内容提取真实目标表，忽略 tmp/temp 临时表。"""
    cleaned = strip_sql_comments_for_target_tables(sql_text)
    identifier = r'(?:"[^"]+"|`[^`]+`|[A-Z_][A-Z0-9_]*)'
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
            ref = normalize_datafactory_target_table_ref(schema, table)
            if ref and ref not in seen:
                seen.add(ref)
                refs.append(ref)
    return refs


def extract_datafactory_markdown_target_tables(section, source_sql='', fallback_target_table=''):
    """优先读取 Markdown 目标表元数据，其次解析 SQL，最后回退标题目标。"""
    target_refs = []
    target_line = re.search(r'^\s*目标表\s*[:：]\s*(.+?)\s*$', section or '', re.MULTILINE)
    if target_line:
        target_refs = [
            item.strip()
            for item in re.split(r'[,，;；、\s]+', target_line.group(1))
            if item.strip()
        ]
    if not target_refs:
        target_refs = extract_datafactory_target_tables_from_sql(source_sql)
    if not target_refs:
        target_refs = [fallback_target_table]

    aliases = []
    for target_ref in target_refs:
        normalized_target = normalize_datafactory_child_job_table_name(target_ref)
        aliases.extend(datafactory_target_table_aliases(normalized_target))
        # 旧 DF 的上传子作业可按 WN_<HDW表名> 命名，且 select-only 脚本没有
        # INSERT 目标表可供解析。保留 WN_ 原名，同时登记去掉命名空间后的 HDW 表名，
        # 使 FIN_QCTAG_COST_ACCT 能命中已缓存的 WN_FIN_QCTAG_COST_ACCT 抽取 SQL。
        if normalized_target.startswith('WN_') and len(normalized_target) > len('WN_'):
            aliases.extend(datafactory_target_table_aliases(normalized_target[len('WN_'):]))
    return ordered_unique_upper(aliases)


def parse_datafactory_old_job_source_sql_map(markdown_text):
    """从旧 DataFactory SQL Markdown 中解析目标表到子作业 SQL。"""
    if not markdown_text:
        return {}

    result = {}
    heading_pattern = re.compile(r'^##\s+子作业\s+\d+\s+\(\s*\S+?\s*-\s*([^)]+?)\s*\)\s*$', re.MULTILINE)
    matches = list(heading_pattern.finditer(markdown_text))
    for index, match in enumerate(matches):
        target_table = normalize_datafactory_child_job_table_name(match.group(1))
        if not target_table:
            continue
        section_start = match.end()
        section_end = matches[index + 1].start() if index + 1 < len(matches) else len(markdown_text)
        section = markdown_text[section_start:section_end]
        sql_match = re.search(r'```(?:sql)?\s*(.*?)```', section, re.IGNORECASE | re.DOTALL)
        if sql_match:
            source_sql = strip_datafactory_annotation_continuation_lines(sql_match.group(1).strip())
            for alias in extract_datafactory_markdown_target_tables(section, source_sql, target_table):
                result.setdefault(alias, source_sql)
    return result


def iter_datafactory_old_job_sql_script_paths(sql_dir):
    if not os.path.isdir(sql_dir):
        return []
    paths = []
    for root, _dirs, filenames in os.walk(sql_dir):
        for filename in filenames:
            if filename.endswith('_sql_scripts.md'):
                paths.append(os.path.join(root, filename))
    return sorted(paths)


def iter_datafactory_old_job_sql_dirs(sql_dir=None):
    """返回旧 DF SQL 缓存目录；显式 source_sql 缓存优先，仓库级缓存只补缺失。"""
    primary_dir = os.path.abspath(sql_dir or resolve_datafactory_source_sql_dir())
    dirs = [primary_dir]
    repo_cache_dir = os.path.abspath(
        os.path.join(BASE_DIR, '..', '..', '..', 'source_sql', 'datafactory_old_job')
    )
    if repo_cache_dir not in dirs:
        dirs.append(repo_cache_dir)
    current = primary_dir
    seen_ancestors = set()
    while True:
        current = os.path.dirname(current)
        if not current or current in seen_ancestors:
            break
        seen_ancestors.add(current)
        candidate = os.path.join(current, 'datafactory-old-job-sql-extractor')
        if candidate not in dirs:
            dirs.append(candidate)
        parent = os.path.dirname(current)
        if parent == current:
            break
    return dirs


def resolve_source_sql_dir(db_config=None):
    """返回统一 source_sql 缓存目录。"""
    db_config = db_config or CURRENT_DB_CONFIG or {}
    raw_dir = str(db_config.get('source_sql_dir') or DEFAULT_SOURCE_SQL_DIR).strip()
    return os.path.abspath(raw_dir or DEFAULT_SOURCE_SQL_DIR)


def resolve_app_indicator_extract_logic_cache(db_config=None):
    """返回 ADS/DWS/DIM source_sql 快照路径。"""
    db_config = db_config or CURRENT_DB_CONFIG or {}
    explicit_cache = str(db_config.get('extract_logic_cache') or '').strip()
    if explicit_cache:
        return os.path.abspath(explicit_cache)
    return os.path.join(resolve_source_sql_dir(db_config), 'app_indicator_extract_logic.json')


def resolve_datafactory_source_sql_dir(db_config=None):
    """返回 DF HDW source_sql Markdown 缓存目录。"""
    return os.path.join(resolve_source_sql_dir(db_config), 'datafactory_old_job')


def resolve_datafactory_job_relations_cache_path(sql_dir=None, db_config=None):
    """返回 DF 作业清单缓存路径。"""
    if sql_dir:
        source_sql_dir = os.path.dirname(os.path.abspath(sql_dir))
    else:
        source_sql_dir = resolve_source_sql_dir(db_config)
    return os.path.join(source_sql_dir, DATAFACTORY_JOB_RELATIONS_CACHE_FILENAME)


def load_datafactory_job_relations_cache(sql_dir=None, db_config=None):
    """读取已保存的 DF 父子作业清单；读取失败时返回空清单。"""
    cache_path = resolve_datafactory_job_relations_cache_path(sql_dir=sql_dir, db_config=db_config)
    if not os.path.isfile(cache_path):
        return []
    try:
        with open(cache_path, 'r', encoding='utf-8') as f:
            payload = json.load(f)
    except (OSError, TypeError, ValueError):
        return []
    jobs = payload.get('jobs') if isinstance(payload, dict) else []
    return jobs if isinstance(jobs, list) else []


def normalize_datafactory_child_job_table_name(child_job_name):
    """从旧 DF 子作业名还原可匹配的目标表名。"""
    name = str(child_job_name or '').strip()
    while name:
        stripped = name
        # 子作业常以“物理表名（中文业务说明）”命名；括号说明不属于表名。
        # 同时兼容半角与全角括号，避免 WN_FIN_QCTAG_COST_ACCT（成本核算事实表）
        # 无法还原为其真实子作业表名。
        stripped = re.sub(r'[（(][^（）()]*[）)]\s*$', '', stripped).strip()
        for suffix in DATAFACTORY_SYNC_JOB_SUFFIXES:
            if stripped.endswith(suffix):
                stripped = stripped[:-len(suffix)].strip()
                break
        else:
            stripped = DATAFACTORY_CHILD_JOB_VERSION_SUFFIX_PATTERN.sub('', stripped).strip()
            stripped = DATAFACTORY_CHILD_JOB_DESCRIPTION_SUFFIX_PATTERN.sub(r'\1', stripped).rstrip('-_ ').strip()
        if stripped == name:
            break
        name = stripped
    return normalize_datafactory_target_table_name(name)


def datafactory_child_job_table_candidates(child_job_name):
    """返回可由一个 DF 子作业名严格证明的目标表候选。"""
    child_table = normalize_datafactory_child_job_table_name(child_job_name)
    if not child_table:
        return []
    candidates = [child_table]
    # WN_ 是部分上传作业的命名空间，不是 HDW 事实表名本身。保留原名以继续
    # 识别中间库模式，同时允许 FIN_QCTAG_COST_ACCT 命中 WN_FIN_QCTAG_COST_ACCT。
    if child_table.startswith('WN_') and len(child_table) > len('WN_'):
        candidates.append(child_table[len('WN_'):])
    return ordered_unique_upper(candidates)


def datafactory_parent_job_priority(parent_job_name):
    """父作业优先级：机构化（_60）> 普通> WN_DataUpLoad- 通用兜底。

    返回值越小越优先。同一张 HDW 表可能同时挂在通用作业和机构化作业下，
    机构化版本才是当前目标环境的真实口径，故必须优先使用。
    """
    name = str(parent_job_name or '').strip()
    if name.upper().startswith(DATAFACTORY_FALLBACK_PARENT_JOB_PREFIX.upper()):
        return 2
    if DATAFACTORY_ORG_PARENT_JOB_SUFFIX_PATTERN.search(name):
        return 0
    return 1


def infer_datafactory_old_job_relation_from_saved_relations(table_name, sql_dir=None):
    """从已保存 DF 作业清单按子作业表名反查真实父作业关系。

    同一张表可能命中多个子作业（归一化后表名相同），按父作业优先级择优：
    带 _60 的机构化作业优先，WN_DataUpLoad- 前缀的通用兜底作业最后使用。
    同优先级内保持清单原有顺序，保证结果稳定可复现。
    """
    candidate_tables = set(datafactory_hdw_source_table_candidates(table_name))
    if not candidate_tables:
        return {}
    selected_org_id = str((CURRENT_DB_CONFIG or {}).get('datafactory_org_id') or '').strip()
    matched = []
    for job in load_datafactory_job_relations_cache(sql_dir=sql_dir):
        if not isinstance(job, dict):
            continue
        if selected_org_id and str(job.get('org_id') or '').strip() != selected_org_id:
            continue
        parent_job_name = str(job.get('parent_job_name') or '').strip()
        parent_job_id = str(job.get('parent_job_id') or '').strip()
        child_tables = set(datafactory_child_job_table_candidates(job.get('child_job_name')))
        if (parent_job_name or parent_job_id) and child_tables.intersection(candidate_tables):
            matched.append(
                {
                    'parent_job_name': parent_job_name,
                    'parent_job_id': parent_job_id,
                    'child_job_name': str(job.get('child_job_name') or '').strip(),
                    'child_job_id': str(job.get('child_job_id') or '').strip(),
                    'org_id': str(job.get('org_id') or '').strip(),
                    'org_name': str(job.get('org_name') or '').strip(),
                }
            )
    if not matched:
        return {}
    best = min(datafactory_parent_job_priority(item['parent_job_name']) for item in matched)
    return next(item for item in matched if datafactory_parent_job_priority(item['parent_job_name']) == best)


def infer_datafactory_old_job_name_from_saved_relations(table_name, sql_dir=None):
    """从已保存 DF 作业清单按子作业表名推断父作业名。"""
    relation = infer_datafactory_old_job_relation_from_saved_relations(table_name, sql_dir=sql_dir)
    if not relation:
        return ''
    return str(relation.get('parent_job_name') or '').strip()


def infer_datafactory_old_job_relation_for_hdw_table(table_name, sql_dir=None):
    """只按已保存 DF 作业清单的子作业名反查父作业关系。"""
    table_name = normalize_datafactory_target_table_name(table_name)
    return infer_datafactory_old_job_relation_from_saved_relations(table_name, sql_dir=sql_dir)


def infer_wn_intermediate_relation_for_hdw_table(table_name, sql_dir=None):
    """识别三方中间库模式：HDW 表没有 DF 子作业，但存在 WN_ 前缀子作业。"""
    table_name = normalize_datafactory_target_table_name(table_name)
    if not table_name or table_name.startswith('WN_'):
        return {}
    return infer_datafactory_old_job_relation_for_hdw_table(f'WN_{table_name}', sql_dir=sql_dir)


def infer_datafactory_old_job_name_for_hdw_table(table_name, sql_dir=None):
    """只按已保存 DF 作业清单的子作业名反查父作业名。"""
    relation = infer_datafactory_old_job_relation_for_hdw_table(table_name, sql_dir=sql_dir)
    if not relation:
        return ''
    return str(relation.get('parent_job_name') or '').strip()
    return ''


def load_datafactory_old_job_ods_dependency_map(sql_dir=None):
    """加载旧 DataFactory SQL Markdown，作为 HDW->ODS 的补充映射来源。"""
    result = {}
    for source_dir in iter_datafactory_old_job_sql_dirs(sql_dir):
        if not os.path.isdir(source_dir):
            continue
        for path in iter_datafactory_old_job_sql_script_paths(source_dir):
            try:
                with open(path, 'r', encoding='utf-8') as f:
                    mapping = parse_datafactory_old_job_ods_dependency_map(f.read())
            except OSError:
                continue
            for table, ods_tables in mapping.items():
                result[table] = ordered_unique_upper(result.get(table, []) + ods_tables)
    return result


def datafactory_source_sql_projection_field_count(table_name, source_sql):
    """返回 source_sql 对目标表可解析出的落表字段数量。"""
    table_name = normalize_datafactory_target_table_name(table_name)
    if not table_name or not source_sql:
        return 0
    candidate_tables = set(datafactory_target_table_aliases(table_name))
    best_count = 0
    for candidate_table in candidate_tables:
        columns = extract_insert_target_columns(source_sql, candidate_table)
        best_count = max(best_count, len(columns))
    if best_count:
        return best_count
    try:
        projections = extract_insert_projection_maps(source_sql)
    except Exception:
        projections = []
    for projection in projections:
        target_table = normalize_datafactory_target_table_name(projection.get('target_table'))
        if target_table not in candidate_tables:
            continue
        best_count = max(best_count, len(projection.get('expression_map') or {}))
    return best_count


def datafactory_source_sql_path_specificity(table_name, path):
    """同表候选分数：目标表专属缓存文件优先于父作业宽脚本。"""
    if not path:
        return 0
    base_name = os.path.basename(path).upper()
    score = 0
    for candidate_table in datafactory_target_table_aliases(table_name):
        candidate_table = normalize_datafactory_target_table_name(candidate_table)
        if not candidate_table:
            continue
        if f"__{candidate_table}_SQL_SCRIPTS.MD" in base_name:
            score = max(score, 2)
        elif candidate_table in base_name:
            score = max(score, 1)
    return score


def datafactory_source_sql_org_specificity(path, db_config=None):
    """按当前 DF 组织选择缓存。

    明确组织时，目标 ``org_<id>`` 目录得 2 分，其他组织目录返回 -1 并必须
    被调用方拒绝；不位于任何 ``org_*`` 目录的公共缓存返回 0，仍可作为共享
    source_sql 使用。未配置组织时不区分目录。
    """
    selected_org_id = str(
        (db_config or CURRENT_DB_CONFIG or {}).get('datafactory_org_id') or ''
    ).strip()
    if not selected_org_id or not path:
        return 0

    path_parts = {
        str(part).strip().lower()
        for part in os.path.normpath(os.path.abspath(path)).split(os.sep)
        if str(part).strip()
    }
    expected_part = f'org_{selected_org_id}'.lower()
    if expected_part in path_parts:
        return 2
    if any(re.fullmatch(r'org_[a-z0-9_-]+', part) for part in path_parts):
        return -1
    return 0


def datafactory_source_sql_candidate_score(table_name, source_sql, path='', db_config=None):
    """为同一 HDW 目标表的旧 DF 脚本打分，组织身份优先于字段宽度。"""
    return (
        datafactory_source_sql_org_specificity(path, db_config=db_config),
        datafactory_source_sql_projection_field_count(table_name, source_sql),
        datafactory_source_sql_path_specificity(table_name, path),
    )


def canonicalize_datafactory_source_sql_candidate(source_sql):
    """同分候选去重；仅格式不同的 SQL 视为同一份来源。"""
    return re.sub(
        r'\s+',
        ' ',
        strip_sql_comments(source_sql or '').strip().rstrip(';').strip(),
    ).upper()


def is_preferred_datafactory_source_sql(
    table_name,
    candidate_sql,
    existing_sql='',
    candidate_path='',
    existing_path='',
    db_config=None,
):
    """判断同目标表 candidate 是否比 existing 更适合作为 source_sql。"""
    if not is_usable_source_sql(candidate_sql):
        return False
    selected_org_id = str(
        (db_config or CURRENT_DB_CONFIG or {}).get('datafactory_org_id') or ''
    ).strip()
    if selected_org_id and datafactory_source_sql_org_specificity(
        candidate_path,
        db_config=db_config,
    ) < 0:
        return False
    if not is_usable_source_sql(existing_sql):
        return True
    candidate_score = datafactory_source_sql_candidate_score(
        table_name,
        candidate_sql,
        candidate_path,
        db_config=db_config,
    )
    existing_score = datafactory_source_sql_candidate_score(
        table_name,
        existing_sql,
        existing_path,
        db_config=db_config,
    )
    return candidate_score > existing_score


def merge_datafactory_source_sql_candidate(
    result,
    result_paths,
    table_name,
    source_sql,
    source_path,
    ambiguous_tables=None,
    db_config=None,
):
    table_name = normalize_datafactory_target_table_name(table_name)
    if not table_name or not source_sql:
        return
    selected_org_id = str(
        (db_config or CURRENT_DB_CONFIG or {}).get('datafactory_org_id') or ''
    ).strip()
    if selected_org_id and datafactory_source_sql_org_specificity(
        source_path,
        db_config=db_config,
    ) < 0:
        return
    existing_sql = result.get(table_name, '')
    existing_path = result_paths.get(table_name, '')
    if is_preferred_datafactory_source_sql(
        table_name,
        source_sql,
        existing_sql,
        candidate_path=source_path,
        existing_path=existing_path,
        db_config=db_config,
    ):
        result[table_name] = source_sql
        result_paths[table_name] = source_path
        if ambiguous_tables is not None:
            ambiguous_tables.discard(table_name)
        return


def load_datafactory_old_job_source_sql_map(sql_dir=None):
    """加载旧 DataFactory SQL Markdown，作为缺失 HDW source_sql 的补充来源。"""
    source_dirs = [
        os.path.abspath(source_dir)
        for source_dir in iter_datafactory_old_job_sql_dirs(sql_dir)
        if os.path.isdir(source_dir)
    ]
    markdown_files_by_dir = []
    signature_rows = []
    for source_dir in source_dirs:
        markdown_files = []
        for path in iter_datafactory_old_job_sql_script_paths(source_dir):
            try:
                stat = os.stat(path)
            except OSError:
                continue
            markdown_files.append((stat.st_mtime, path, path))
            signature_rows.append((path, stat.st_mtime_ns, stat.st_size))
        markdown_files_by_dir.append(markdown_files)

    selected_org_id = str((CURRENT_DB_CONFIG or {}).get('datafactory_org_id') or '').strip()
    cache_key = (tuple(source_dirs), selected_org_id)
    cache_signature = tuple(signature_rows)
    cached = DATAFACTORY_OLD_JOB_SOURCE_SQL_MAP_CACHE.get(cache_key)
    if cached and cached.get('signature') == cache_signature:
        return dict(cached.get('mapping') or {})

    result = {}
    result_paths = {}
    for source_dir_index, source_dir in enumerate(source_dirs):
        dir_result = {}
        dir_result_paths = {}
        markdown_files = markdown_files_by_dir[source_dir_index]

        for _, _, path in sorted(markdown_files):
            try:
                with open(path, 'r', encoding='utf-8') as f:
                    mapping = parse_datafactory_old_job_source_sql_map(f.read())
            except OSError:
                continue
            for table, source_sql in mapping.items():
                merge_datafactory_source_sql_candidate(
                    dir_result,
                    dir_result_paths,
                    table,
                    source_sql,
                    path,
                    db_config=CURRENT_DB_CONFIG,
                )
        if source_dir_index == 0:
            for table, source_sql in dir_result.items():
                result[table] = source_sql
                result_paths[table] = dir_result_paths.get(table, '')
        else:
            for table, source_sql in dir_result.items():
                if table not in result:
                    result[table] = source_sql
                    result_paths[table] = dir_result_paths.get(table, '')
    DATAFACTORY_OLD_JOB_SOURCE_SQL_MAP_CACHE[cache_key] = {
        'signature': cache_signature,
        'mapping': dict(result),
    }
    return result


def refresh_datafactory_old_job_sql_scripts(
    config_path=None,
    job_name=None,
    job_id=None,
    timeout_seconds=None,
    output_dir=None,
    target_tables=None,
):
    """实时调用内置 DataFactory SQL 提取器刷新旧 DataFactory SQL Markdown。"""
    global DATAFACTORY_OLD_JOB_LAST_REFRESH_ERROR
    DATAFACTORY_OLD_JOB_LAST_REFRESH_ERROR = ''
    script_path = os.path.join(DATAFACTORY_OLD_JOB_SQL_DIR, 'scripts', 'get_job_sql.py')
    config_path = config_path or DATAFACTORY_OLD_JOB_CONFIG_PATH
    timeout_seconds = timeout_seconds or DATAFACTORY_OLD_JOB_REFRESH_TIMEOUT_SECONDS
    output_dir = output_dir or resolve_datafactory_source_sql_dir()

    if not os.path.isfile(script_path):
        DATAFACTORY_OLD_JOB_LAST_REFRESH_ERROR = f"未找到旧 DataFactory SQL 提取脚本：{script_path}"
        print(f"  ⚠️ {DATAFACTORY_OLD_JOB_LAST_REFRESH_ERROR}")
        return False
    if not os.path.isfile(config_path):
        DATAFACTORY_OLD_JOB_LAST_REFRESH_ERROR = f"未找到旧 DataFactory SQL 提取配置：{config_path}"
        print(f"  ⚠️ {DATAFACTORY_OLD_JOB_LAST_REFRESH_ERROR}")
        return False

    cmd = [sys.executable, script_path, config_path]
    if job_name:
        cmd.append(job_name)
    if job_id:
        cmd.extend(['--job-id', str(job_id).strip()])
    for target_table in target_tables or []:
        target_table = str(target_table or '').strip()
        if target_table:
            cmd.extend(['--target-table', target_table])

    try:
        os.makedirs(output_dir, exist_ok=True)
        result = subprocess.run(
            cmd,
            cwd=output_dir,
            text=True,
            capture_output=True,
            timeout=timeout_seconds,
        )
    except (OSError, subprocess.TimeoutExpired) as exc:
        DATAFACTORY_OLD_JOB_LAST_REFRESH_ERROR = str(exc)
        print(f"  ⚠️ 内置 DataFactory SQL 提取器实时刷新失败：{DATAFACTORY_OLD_JOB_LAST_REFRESH_ERROR}")
        return False

    if result.returncode != 0:
        detail = '\n'.join(part for part in ((result.stdout or '').strip(), (result.stderr or '').strip()) if part)
        if len(detail) > 800:
            detail = detail[:800] + '...'
        DATAFACTORY_OLD_JOB_LAST_REFRESH_ERROR = detail or '内置 DataFactory SQL 提取器返回非零退出码'
        if detail:
            print(f"  ⚠️ 内置 DataFactory SQL 提取器实时刷新失败：{detail}")
        else:
            print("  ⚠️ 内置 DataFactory SQL 提取器实时刷新失败")
        return False

    return True


def is_datafactory_refreshable_hdw_table(table_name, sql_dir=None):
    """判断 HDW 表是否能按 DF 作业清单反查父作业后刷新旧 DataFactory source_sql。"""
    table_name = normalize_datafactory_target_table_name(table_name)
    if not table_name:
        return False
    return any(
        bool(infer_datafactory_old_job_relation_for_hdw_table(candidate, sql_dir=sql_dir))
        for candidate in datafactory_hdw_source_table_candidates(table_name)
    )


def load_datafactory_old_job_source_sql_map_with_refresh(
    required_table,
    datafactory_source_map=None,
    sql_dir=None,
    force_refresh=False,
    refresh_context=None,
):
    """按需刷新旧 DataFactory SQL，并重读缺失 HDW 表的 source_sql 映射。"""
    global DATAFACTORY_OLD_JOB_LAST_REFRESH_ERROR
    sql_dir = sql_dir or resolve_datafactory_source_sql_dir()
    source_map = (
        datafactory_source_map
        if datafactory_source_map is not None
        else load_datafactory_old_job_source_sql_map(sql_dir)
    )
    required_table_upper = (required_table or '').upper()
    candidate_tables = datafactory_hdw_source_table_candidates(required_table_upper)
    if not required_table_upper:
        return source_map
    if not force_refresh and any(source_map.get(candidate) for candidate in candidate_tables):
        return source_map
    if should_never_refresh_source_sql():
        return source_map
    if not force_refresh and required_table_upper in DATAFACTORY_OLD_JOB_REFRESH_FAILURE_BY_TABLE:
        DATAFACTORY_OLD_JOB_LAST_REFRESH_ERROR = DATAFACTORY_OLD_JOB_REFRESH_FAILURE_BY_TABLE[required_table_upper]
        return source_map

    job_relation = infer_datafactory_old_job_relation_for_hdw_table(required_table_upper, sql_dir=sql_dir)
    job_name = str((job_relation or {}).get('parent_job_name') or '').strip()
    job_id = str((job_relation or {}).get('parent_job_id') or '').strip()
    if not job_name and not job_id:
        DATAFACTORY_OLD_JOB_LAST_REFRESH_ERROR = (
            f"DF 作业清单未按子作业名找到 {required_table_upper} 的父作业，"
            "请先刷新 source_sql/datafactory_job_relations.json"
        )
        DATAFACTORY_OLD_JOB_REFRESH_FAILURE_BY_TABLE[required_table_upper] = DATAFACTORY_OLD_JOB_LAST_REFRESH_ERROR
        print(f"  ⚠️ {DATAFACTORY_OLD_JOB_LAST_REFRESH_ERROR}")
        return source_map
    refresh_key = datafactory_refresh_key(required_table_upper, job_name, job_id=job_id)
    if refresh_context is not None:
        refreshed_jobs = refresh_context_set(refresh_context, 'datafactory_refreshed_jobs')
        failed_jobs = refresh_context_dict(refresh_context, 'datafactory_failed_jobs')
        if refresh_key in refreshed_jobs:
            refreshed_map = load_datafactory_old_job_source_sql_map(sql_dir)
            return refreshed_map or source_map
        if refresh_key in failed_jobs:
            DATAFACTORY_OLD_JOB_LAST_REFRESH_ERROR = failed_jobs[refresh_key]
            return source_map

    print(
        f"  🔄 HDW 表 {required_table_upper} "
        f"{'强制刷新' if force_refresh else '未在旧 DataFactory SQL 缓存命中，补取'}"
        "内置 DataFactory SQL 提取器"
    )
    refresh_kwargs = {
        'job_name': job_name,
        'output_dir': sql_dir,
        'target_tables': candidate_tables,
    }
    if job_id:
        refresh_kwargs['job_id'] = job_id
    if not refresh_datafactory_old_job_sql_scripts(**refresh_kwargs):
        failure = DATAFACTORY_OLD_JOB_LAST_REFRESH_ERROR or '旧 DataFactory SQL 实时刷新失败'
        DATAFACTORY_OLD_JOB_REFRESH_FAILURE_BY_TABLE[required_table_upper] = failure
        if refresh_context is not None:
            refresh_context_dict(refresh_context, 'datafactory_failed_jobs')[refresh_key] = failure
        return source_map

    if refresh_context is not None:
        refresh_context_set(refresh_context, 'datafactory_refreshed_jobs').add(refresh_key)

    refreshed_map = load_datafactory_old_job_source_sql_map(sql_dir)
    if not any(refreshed_map.get(candidate) for candidate in candidate_tables):
        DATAFACTORY_OLD_JOB_LAST_REFRESH_ERROR = f"旧 DataFactory SQL 实时刷新后仍未找到 {required_table_upper}"
        DATAFACTORY_OLD_JOB_REFRESH_FAILURE_BY_TABLE[required_table_upper] = DATAFACTORY_OLD_JOB_LAST_REFRESH_ERROR
        print(f"  ⚠️ {DATAFACTORY_OLD_JOB_LAST_REFRESH_ERROR}")
    return refreshed_map


def datafactory_old_refresh_failure_message():
    """返回最近一次旧 DataFactory 实时刷新失败原因。"""
    detail = (DATAFACTORY_OLD_JOB_LAST_REFRESH_ERROR or '').strip()
    return f"；实时获取失败：{detail}" if detail else ''


def create_source_sql_refresh_context():
    """创建单次生成任务内共享的 source_sql 刷新去重状态。"""
    return {
        'app_indicator_refreshed_tables': set(),
        'app_indicator_failed_tables': set(),
        'app_indicator_failed_table_errors': {},
        'datafactory_refreshed_jobs': set(),
        'datafactory_failed_jobs': {},
    }


def refresh_context_set(refresh_context, key):
    if refresh_context is None:
        return set()
    value = refresh_context.setdefault(key, set())
    if not isinstance(value, set):
        value = set(value or [])
        refresh_context[key] = value
    return value


def refresh_context_dict(refresh_context, key):
    if refresh_context is None:
        return {}
    value = refresh_context.setdefault(key, {})
    if not isinstance(value, dict):
        value = {}
        refresh_context[key] = value
    return value


def app_indicator_refresh_key(layer, table_name):
    return f"{str(layer or '').strip().upper()}:{str(table_name or '').strip().upper()}"


def record_app_indicator_fetch_failure(layer, table_name, message, refresh_context=None):
    """记录 appIndicator 单表 source_sql 实时获取失败原因，供后续层级报错引用。"""
    refresh_key = app_indicator_refresh_key(layer, table_name)
    detail = str(message or '').strip()
    if not refresh_key or not detail:
        return
    APP_INDICATOR_FETCH_FAILURE_BY_TABLE[refresh_key] = detail
    if refresh_context is not None:
        refresh_context_dict(refresh_context, 'app_indicator_failed_table_errors')[refresh_key] = detail


def clear_app_indicator_fetch_failure(layer, table_name, refresh_context=None):
    refresh_key = app_indicator_refresh_key(layer, table_name)
    APP_INDICATOR_FETCH_FAILURE_BY_TABLE.pop(refresh_key, None)
    if refresh_context is not None:
        refresh_context_dict(refresh_context, 'app_indicator_failed_table_errors').pop(refresh_key, None)


def app_indicator_fetch_failure_detail(layer, table_name, refresh_context=None):
    refresh_key = app_indicator_refresh_key(layer, table_name)
    detail = ''
    if refresh_context is not None:
        detail = refresh_context_dict(refresh_context, 'app_indicator_failed_table_errors').get(refresh_key, '')
    return detail or APP_INDICATOR_FETCH_FAILURE_BY_TABLE.get(refresh_key, '')


def app_indicator_source_sql_missing_reason(layer, table_name, refresh_context=None):
    """返回缺失 appIndicator source_sql 的精确原因；没有实时失败时为空。"""
    detail = app_indicator_fetch_failure_detail(layer, table_name, refresh_context=refresh_context)
    if not detail:
        return ''
    layer = str(layer or '').strip().upper()
    return f"；实时获取 {layer} source_sql 失败：{detail}"


def datafactory_refresh_key(table_name, job_name, job_id=None):
    job_name = str(job_name or '').strip()
    job_id = str(job_id or '').strip()
    table_name = normalize_datafactory_target_table_name(table_name)
    if job_id:
        return f"job-id:{job_id}:table:{table_name}"
    return f"job:{job_name}:table:{table_name}" if job_name else f"table:{table_name}"


def datafactory_hdw_source_table_candidates(table_name):
    """返回旧 DataFactory 可证明的 HDW 目标表候选，禁止模糊表名匹配。"""
    table_name = normalize_datafactory_target_table_name(table_name)
    if not table_name:
        return []
    aliases = [table_name]
    aliases.extend(PROVEN_DATAFACTORY_HDW_TABLE_ALIASES.get(table_name, ()))
    return ordered_unique_upper(aliases)


def resolve_datafactory_source_sql_for_hdw_table(table_name, datafactory_source_map=None, force_refresh=False, refresh_context=None):
    """按精确目标表或受控别名获取旧 DataFactory source_sql。"""
    table_name = normalize_datafactory_target_table_name(table_name)
    if not table_name:
        return '', '', datafactory_source_map or {}

    source_map = load_datafactory_old_job_source_sql_map_with_refresh(
        table_name,
        datafactory_source_map=datafactory_source_map,
        force_refresh=force_refresh,
        refresh_context=refresh_context,
    )
    for candidate in datafactory_hdw_source_table_candidates(table_name):
        source_sql = source_map.get(candidate, '')
        if source_sql:
            return candidate, source_sql, source_map
    return table_name, '', source_map


def find_preferred_cached_datafactory_source_sql(table_name, existing_source_sql, datafactory_source_map=None):
    """只从本地缓存查找比当前 source_sql 更完整的同表旧 DF 脚本。"""
    table_name = normalize_datafactory_target_table_name(table_name)
    if not table_name:
        return '', '', datafactory_source_map or {}
    source_map = datafactory_source_map if datafactory_source_map is not None else load_datafactory_old_job_source_sql_map()
    for candidate in datafactory_hdw_source_table_candidates(table_name):
        source_sql = source_map.get(candidate, '')
        if is_preferred_datafactory_source_sql(table_name, source_sql, existing_source_sql):
            return candidate, source_sql, source_map
    return '', '', source_map


def should_refresh_source_sql(db_config=None):
    db_config = db_config or CURRENT_DB_CONFIG or {}
    return bool(db_config.get('refresh_extract_logic')) and not should_never_refresh_source_sql(db_config)


def should_never_refresh_source_sql(db_config=None):
    db_config = db_config or CURRENT_DB_CONFIG or {}
    return bool(db_config.get('never_refresh_source_sql'))


PREFER_CACHED_DATAFACTORY_EXISTING_SOURCE_SQL = True


def ensure_datafactory_hdw_table_logic(
    extract_logic,
    table_name,
    datafactory_source_map=None,
    force_refresh=None,
    refresh_context=None,
    prefer_cached_existing=None,
):
    """通过 DataFactory 获取 HDW 表 source_sql，并写回 extract_logic。"""
    table_name = normalize_datafactory_target_table_name(table_name)
    if not table_name:
        return False
    extract_logic = extract_logic if extract_logic is not None else {}
    if force_refresh is None:
        force_refresh = should_refresh_source_sql()
    if prefer_cached_existing is None:
        prefer_cached_existing = PREFER_CACHED_DATAFACTORY_EXISTING_SOURCE_SQL
    existing_mapping = extract_logic.get(table_name.upper(), {})
    existing_source_sql = existing_mapping.get('source_sql', '')
    if not force_refresh and is_usable_source_sql(existing_source_sql):
        if existing_mapping.get('source_sql_source') == 'datafactory_old_job' and prefer_cached_existing:
            datafactory_table, preferred_source_sql, _source_map = find_preferred_cached_datafactory_source_sql(
                table_name,
                existing_source_sql,
                datafactory_source_map=datafactory_source_map,
            )
            if preferred_source_sql:
                mapping = build_extract_mapping(preferred_source_sql, table_name, 'hdw')
                mapping['source_sql_source'] = 'datafactory_old_job'
                if datafactory_table and datafactory_table.upper() != table_name.upper():
                    mapping['datafactory_target_table'] = datafactory_table.upper()
                extract_logic[table_name.upper()] = mapping

                alias_key = (datafactory_table or '').upper()
                if alias_key and alias_key != table_name.upper():
                    alias_mapping = dict(mapping)
                    alias_mapping['target_table'] = alias_key
                    extract_logic[alias_key] = alias_mapping

                print(f"  ✅ 通过 DataFactory 本地缓存更新 HDW 表 {table_name.upper()} source_sql ({len(preferred_source_sql)} 字符)")
        return True
    source_sql = known_view_source_sql(table_name)
    if source_sql:
        mapping = build_extract_mapping(source_sql, table_name, 'hdw')
        mapping['source_sql_source'] = 'builtin_view_definition'
        extract_logic[table_name.upper()] = mapping
        return True
    resolve_kwargs = {
        'datafactory_source_map': datafactory_source_map,
        'force_refresh': force_refresh,
    }
    if refresh_context is not None:
        resolve_kwargs['refresh_context'] = refresh_context
    datafactory_table, source_sql, source_map = resolve_datafactory_source_sql_for_hdw_table(table_name, **resolve_kwargs)
    if not is_usable_source_sql(source_sql):
        if should_never_refresh_source_sql():
            print(f"  ⏭️ HDW 表 {table_name.upper()} 本地缓存未命中，已按“生成时永不刷新 source_sql”跳过自动补取")
        return False

    mapping = build_extract_mapping(source_sql, table_name, 'hdw')
    mapping['source_sql_source'] = 'datafactory_old_job'
    if datafactory_table and datafactory_table.upper() != table_name.upper():
        mapping['datafactory_target_table'] = datafactory_table.upper()
    extract_logic[table_name.upper()] = mapping

    alias_key = (datafactory_table or '').upper()
    if alias_key and alias_key != table_name.upper():
        alias_mapping = dict(mapping)
        alias_mapping['target_table'] = alias_key
        extract_logic[alias_key] = alias_mapping

    action = "刷新" if force_refresh else "补取"
    print(f"  ✅ 通过 DataFactory {action} HDW 表 {table_name.upper()} source_sql ({len(source_sql)} 字符)")
    return True


def ensure_datafactory_hdw_join_table_logic_from_sql(
    extract_logic,
    hdw_sql,
    hdw_main_table='',
    force_refresh=None,
    refresh_context=None,
):
    """刷新已生成 HDW SQL 中可证明的 DataFactory JOIN 表 source_sql。"""
    if not hdw_sql:
        return []
    hdw_select_sql = extract_select_from_source_sql(strip_sql_line_comments(hdw_sql))
    if not hdw_select_sql:
        return []
    alias_to_table, _table_to_alias = extract_table_alias_map(hdw_select_sql)
    main_table = normalize_datafactory_target_table_name(hdw_main_table)
    refreshed = []
    for table_name in ordered_unique_upper(alias_to_table.values()):
        table_name = normalize_datafactory_target_table_name(table_name)
        if not table_name or table_name == main_table:
            continue
        if not is_datafactory_refreshable_hdw_table(table_name):
            continue
        ensure_kwargs = {'force_refresh': force_refresh}
        if refresh_context is not None:
            ensure_kwargs['refresh_context'] = refresh_context
        if ensure_datafactory_hdw_table_logic(extract_logic, table_name, **ensure_kwargs):
            refreshed.append(table_name)
    return refreshed


def extract_join_on_conditions_for_alias(layer_sql, join_alias):
    """提取上一层 SQL 中指定 JOIN 别名的 ON 条件。"""
    join_alias = (join_alias or '').upper()
    if not layer_sql or not join_alias:
        return []

    select_sql = extract_select_from_source_sql(strip_sql_line_comments(layer_sql))
    span = find_select_clause_span(select_sql)
    if not span:
        return []

    for start, end in iter_top_level_join_spans(select_sql, span[1]):
        join_sql = select_sql[start:end]
        if parse_top_level_join_alias(join_sql) != join_alias:
            continue
        on_start = find_top_level_keyword(join_sql, 0, (r'\bON\b',))
        if on_start == -1:
            return []
        return [
            condition.strip()
            for condition in split_top_level_and_conditions(join_sql[on_start + len('ON'):])
            if condition.strip()
        ]
    return []


def is_self_equality_condition(condition):
    """识别投影后左右完全相同的等值条件，避免别名冲突形成无效约束。"""
    if not condition:
        return False
    match = re.match(r'^\s*(?P<left>.+?)\s*=\s*(?P<right>.+?)\s*$', condition.strip(), re.DOTALL)
    if not match:
        return False
    left = simplify_redundant_expression_parentheses(match.group('left').strip())
    right = simplify_redundant_expression_parentheses(match.group('right').strip())
    return normalize_filter_condition_for_compare(left) == normalize_filter_condition_for_compare(right)


def project_expression_through_multiple_extract_sql(expression, projection_sources):
    """把一个表达式按多个上一层表 source_sql 依次投影。"""
    projected = expression or ''
    for source in projection_sources:
        source_table = source.get('source_table', '')
        source_alias = source.get('source_alias', '')
        source_sql = source.get('source_sql', '')
        if not source_sql:
            continue
        if not any(
            expression_has_qualifier(projected, qualifier)
            for qualifier in (source_table, source_alias)
            if qualifier
        ):
            continue
        projected = project_expression_through_extract_sql(
            projected,
            source_table,
            source_sql,
            upstream_alias=source_alias,
        )
        projected = simplify_metric_case_conditions(projected)
        projected = simplify_redundant_expression_parentheses(projected)
    return projected


def rewrite_projected_temp_table_refs_to_alias(expression, source_select_sql, inlined_select_sql):
    """把最终 INSERT 中的临时表限定名改成内联后顶层可见的派生表别名。"""
    result = expression or ''
    if not result or not source_select_sql or not inlined_select_sql:
        return result

    temp_table = extract_source_table_from_select(source_select_sql)
    if not temp_table or not is_temp_table_ref('', temp_table):
        return result
    temp_alias = extract_source_table_alias_from_select(source_select_sql, temp_table) or temp_table
    visible_alias = first_top_level_source_alias(inlined_select_sql) or single_top_level_source_alias(inlined_select_sql)
    if not visible_alias:
        return result

    for qualifier in ordered_unique_upper((temp_table, temp_alias)):
        if qualifier and qualifier != visible_alias:
            result = re.sub(
                rf'\b{re.escape(qualifier)}\s*\.',
                f'{visible_alias}.',
                result,
                flags=re.IGNORECASE,
            )
    return result


def extract_fields_for_qualifiers(expression, qualifiers):
    """按限定名集合提取字段名，保留首次出现顺序。"""
    qualifier_set = {qualifier.upper() for qualifier in (qualifiers or []) if qualifier}
    return ordered_unique_upper(
        field
        for qualifier, field in extract_ordered_qualified_field_pairs(expression or '')
        if qualifier.upper() in qualifier_set
    )


def rewrite_qualifier_refs(expression, source_qualifiers, target_qualifier):
    """把表达式中的一组限定名统一改成目标限定名。"""
    result = expression or ''
    target_qualifier = (target_qualifier or '').upper()
    if not result or not target_qualifier:
        return result
    for qualifier in sorted(ordered_unique_upper(source_qualifiers or []), key=len, reverse=True):
        if qualifier and qualifier != target_qualifier:
            result = re.sub(
                rf'\b{re.escape(qualifier)}\s*\.',
                f'{target_qualifier}.',
                result,
                flags=re.IGNORECASE,
            )
    return result


def build_projected_dws_table_join_select(join_table, join_alias, join_source_sql, required_fields):
    """把普通 DWS JOIN 表按所需字段投影成可嵌入的 HDW 派生 SELECT。"""
    join_table = normalize_sql_identifier(join_table)
    join_alias = normalize_sql_identifier(join_alias or join_table)
    required_fields = ordered_unique_upper(required_fields or [])
    if not join_table or not join_source_sql or not required_fields:
        return ''

    projected_map = {}
    for field in required_fields:
        projected = project_expression_through_extract_sql(
            f'{join_alias}.{field}',
            join_table,
            join_source_sql,
            upstream_alias=join_alias,
        )
        projected = simplify_metric_case_conditions(projected)
        projected = simplify_redundant_expression_parentheses(projected)
        if (
            not projected
            or expression_has_qualifier(projected, join_table)
            or expression_has_qualifier(projected, join_alias)
        ):
            return ''
        projected_map[field] = projected

    source_probe = ' || '.join(projected_map.values())
    source_select = find_source_select_for_projected_expression(
        join_source_sql,
        join_table,
        source_probe,
        allow_temp_source_inlining=True,
    )
    if not source_select:
        return ''
    rendered = render_projected_select_from_source_select(source_select, projected_map)
    if not rendered or select_uses_temp_sources(rendered):
        return ''
    return rendered


def build_projected_regular_dws_join_clauses(
    layer_select_sql,
    primary_dws_table,
    primary_dws_source_sql,
    primary_dws_calc_alias,
    primary_source_select,
    primary_inlined_select,
    projected_expression,
    extract_logic,
):
    """把 DWS SQL 中实际参与指标的普通 DWS JOIN 投影为 HDW 派生 JOIN。"""
    if (
        not layer_select_sql
        or not primary_dws_table
        or not primary_dws_source_sql
        or not primary_source_select
        or not primary_inlined_select
        or not projected_expression
    ):
        return []

    span = find_select_clause_span(layer_select_sql)
    if not span:
        return []

    clauses = []
    for start, end in iter_top_level_join_spans(layer_select_sql, span[1]):
        parsed = parse_top_level_table_join(layer_select_sql[start:end])
        if not parsed:
            continue
        join_table = parsed.get('table', '')
        join_alias = parsed.get('alias') or join_table
        if not join_table.startswith('DWS_') or join_table == primary_dws_table.upper():
            continue

        join_qualifiers = {join_table, join_alias}
        required_fields = extract_fields_for_qualifiers(projected_expression, join_qualifiers)
        for raw_condition in parsed.get('on_conditions') or []:
            required_fields.extend(extract_fields_for_qualifiers(raw_condition, join_qualifiers))
        required_fields = ordered_unique_upper(required_fields)
        if not required_fields:
            continue

        join_mapping = (extract_logic or {}).get(join_table.upper(), {})
        join_source_sql = join_mapping.get('source_sql', '')
        if not join_source_sql:
            return []

        derived_select = build_projected_dws_table_join_select(
            join_table,
            join_alias,
            join_source_sql,
            required_fields,
        )
        if not derived_select:
            return []

        join_conditions = []
        for raw_condition in parsed.get('on_conditions') or []:
            projected_condition = project_expression_through_extract_sql(
                raw_condition,
                primary_dws_table,
                primary_dws_source_sql,
                upstream_alias=primary_dws_calc_alias,
                expand_temp_projections=False,
            )
            projected_condition = rewrite_projected_temp_table_refs_to_alias(
                projected_condition,
                primary_source_select,
                primary_inlined_select,
            )
            projected_condition = rewrite_base_table_refs_to_top_derived_alias_scope(
                projected_condition,
                primary_inlined_select,
            )
            projected_condition = rewrite_qualifier_refs(
                projected_condition,
                join_qualifiers,
                join_alias,
            )
            projected_condition = simplify_metric_case_conditions(projected_condition)
            projected_condition = simplify_redundant_expression_parentheses(projected_condition)
            if (
                not projected_condition
                or expression_has_qualifier(projected_condition, primary_dws_table)
                or expression_has_qualifier(projected_condition, primary_dws_calc_alias)
                or select_uses_temp_sources(projected_condition)
            ):
                return []
            join_conditions.append(projected_condition)
        if not join_conditions:
            return []

        join_lines = [
            f"{parsed['join_type']} (",
            *[f"    {line}" for line in strip_sql_statement_semicolon(derived_select).splitlines()],
            f") {join_alias}",
            f"  ON {join_conditions[0]}",
        ]
        for condition in join_conditions[1:]:
            join_lines.append(f" AND {condition}")
        clauses.append({
            'alias': join_alias,
            'sql': "\n".join(join_lines),
        })
    return clauses


def extract_top_level_group_by_items(select_sql):
    """提取单条 SELECT 顶层 GROUP BY 表达式。"""
    select_sql = extract_select_from_source_sql(select_sql or '').strip()
    if not select_sql:
        return []
    from_start = find_top_level_keyword(select_sql, 0, (r'\bFROM\b',))
    if from_start == -1:
        return []
    group_start = find_top_level_keyword(select_sql, from_start, (r'\bGROUP\s+BY\b',))
    if group_start == -1:
        return []
    group_match = re.match(r'\bGROUP\s+BY\b', select_sql[group_start:], re.IGNORECASE)
    group_body_start = group_start + (group_match.end() if group_match else len('GROUP BY'))
    group_end = find_top_level_keyword(
        select_sql,
        group_body_start,
        (r'\bHAVING\b', r'\bORDER\s+BY\b', r'\bLIMIT\b', r'\bOFFSET\b', r';'),
    )
    if group_end == -1:
        group_end = len(select_sql)
    return [item.strip() for item in split_sql_csv(select_sql[group_body_start:group_end]) if item.strip()]


def resolve_group_by_output_fields(select_sql, expression_map):
    """把 GROUP BY 字段解析为 SELECT 输出字段名。"""
    expression_map = {field.upper(): expr for field, expr in (expression_map or {}).items()}
    group_fields = []
    normalized_expression_to_field = {
        normalize_filter_condition_for_compare(expr): field
        for field, expr in expression_map.items()
        if expr
    }
    for item in extract_top_level_group_by_items(select_sql):
        field_ref = parse_simple_field_reference(item)
        if field_ref and field_ref[1] in expression_map:
            group_fields.append(field_ref[1])
            continue
        normalized = normalize_filter_condition_for_compare(item)
        field = normalized_expression_to_field.get(normalized)
        if field:
            group_fields.append(field)
    return ordered_unique_upper(group_fields)


def build_qualified_ref_probe_expression(expression, excluded_qualifiers=None):
    """构造只包含指定范围来源字段的可见性探测表达式。"""
    excluded = {qualifier.upper() for qualifier in (excluded_qualifiers or []) if qualifier}
    refs = []
    for qualifier, field in extract_ordered_qualified_field_pairs(expression):
        if qualifier in excluded:
            continue
        refs.append(f"{qualifier}.{field}")
    return ' || '.join(ordered_unique_upper(refs))


def build_main_probe_expression_for_derived_join_context(layer_select_sql, derived_aliases, main_aliases):
    """度量只引用派生 JOIN 时，用 JOIN/WHERE 中的主表字段定位主来源 SELECT。"""
    derived_alias_set = {alias.upper() for alias in (derived_aliases or []) if alias}
    main_alias_set = {alias.upper() for alias in (main_aliases or []) if alias}
    if not layer_select_sql or not derived_alias_set or not main_alias_set:
        return ''

    refs = []

    def add_main_refs(sql_text):
        for qualifier, field in extract_ordered_qualified_field_pairs(sql_text):
            if qualifier.upper() in main_alias_set:
                refs.append(f"{qualifier}.{field}")

    span = find_select_clause_span(layer_select_sql)
    if span:
        for start, end in iter_top_level_join_spans(layer_select_sql, span[1]):
            parsed = parse_top_level_derived_join(layer_select_sql[start:end])
            if not parsed or parsed.get('alias', '').upper() not in derived_alias_set:
                continue
            add_main_refs(' AND '.join(parsed.get('on_conditions') or []))

    for condition in extract_top_level_where_conditions_from_select(layer_select_sql):
        add_main_refs(condition)

    return ' || '.join(ordered_unique_upper(refs))


def parse_top_level_derived_join(join_sql):
    """解析顶层派生表 JOIN，返回 join_type、alias、select_sql 和 ON 条件。"""
    if not join_sql:
        return {}
    join_match = re.match(
        r'\s*((?:LEFT|RIGHT|INNER|FULL)\s+JOIN|JOIN)\s+',
        join_sql,
        re.IGNORECASE,
    )
    if not join_match:
        return {}
    rest_start = join_match.end()
    rest = join_sql[rest_start:].lstrip()
    leading_gap = len(join_sql[rest_start:]) - len(rest)
    open_index = rest_start + leading_gap
    if open_index >= len(join_sql) or join_sql[open_index] != '(':
        return {}
    inner_start = skip_sql_gap(join_sql, open_index + 1)
    if not re.match(r'\bSELECT\b', join_sql[inner_start:], re.IGNORECASE):
        return {}
    close_index = find_matching_parenthesis(join_sql, open_index)
    if close_index == -1:
        return {}
    alias_match = re.match(
        r'\s*(?:AS\s+)?([A-Z_][A-Z0-9_]*)\b',
        join_sql[close_index + 1:],
        re.IGNORECASE,
    )
    if not alias_match:
        return {}
    alias = alias_match.group(1).upper()
    on_start = find_top_level_keyword(join_sql, close_index + 1, (r'\bON\b',))
    if on_start == -1:
        return {}
    on_conditions = [
        condition.strip()
        for condition in split_top_level_and_conditions(join_sql[on_start + len('ON'):])
        if condition.strip()
    ]
    return {
        'join_type': re.sub(r'\s+', ' ', join_match.group(1).upper()),
        'alias': alias,
        'select_sql': join_sql[inner_start:close_index].strip(),
        'on_conditions': on_conditions,
    }


def parse_top_level_table_join(join_sql):
    """解析顶层普通表 JOIN，返回 join_type、table、alias 和 ON 条件。"""
    if not join_sql:
        return {}
    join_match = re.match(
        r'\s*((?:LEFT|RIGHT|INNER|FULL)\s+JOIN|JOIN)\s+',
        join_sql,
        re.IGNORECASE,
    )
    if not join_match:
        return {}
    rest = join_sql[join_match.end():].lstrip()
    if rest.startswith('('):
        return {}
    table_match = re.match(
        r'(?:(?P<schema>@?[A-Z_][A-Z0-9_]*)\.)?'
        r'(?P<table>[A-Z_][A-Z0-9_]*)'
        r'(?:\s+(?:AS\s+)?'
        r'(?P<alias>(?!(?:ON|WHERE|JOIN|LEFT|RIGHT|INNER|FULL|GROUP|ORDER)\b)[A-Z_][A-Z0-9_]*))?',
        rest,
        re.IGNORECASE,
    )
    if not table_match:
        return {}
    on_start = find_top_level_keyword(join_sql, join_match.end(), (r'\bON\b',))
    if on_start == -1:
        return {}
    table = normalize_sql_identifier(table_match.group('table'))
    alias = normalize_sql_identifier(table_match.group('alias') or table)
    on_conditions = [
        condition.strip()
        for condition in split_top_level_and_conditions(join_sql[on_start + len('ON'):])
        if condition.strip()
    ]
    return {
        'join_type': re.sub(r'\s+', ' ', join_match.group(1).upper()),
        'schema': normalize_sql_identifier(table_match.group('schema') or ''),
        'table': table,
        'alias': alias,
        'on_conditions': on_conditions,
    }


def render_projected_select_from_source_select(source_select_sql, expression_map, group_fields=None, extra_conditions=None):
    """按投影表达式重渲染一个来源 SELECT，保留 FROM/JOIN/WHERE 并可追加 GROUP BY。"""
    if not source_select_sql or not expression_map:
        return ''
    span = find_select_clause_span(source_select_sql)
    if not span:
        return ''
    _alias_to_table, table_to_alias = extract_table_alias_map(source_select_sql)
    normalized_map = {
        field.upper(): normalize_expression_aliases(expr, table_to_alias)
        for field, expr in expression_map.items()
        if field and expr
    }
    if not normalized_map:
        return ''

    select_items = [
        f"    {normalized_map[field]} AS {field}"
        for field in normalized_map
    ]
    tail = source_select_sql[span[1]:].strip().rstrip(';')
    tail = normalize_expression_aliases(tail, table_to_alias)
    tail = strip_grouping_tail(tail)
    tail = normalize_from_join_aliases_to_table_names(tail)
    tail = normalize_datafactory_cte_join_comparisons(tail)
    tail = strip_increment_placeholder_conditions(tail)
    tail = strip_query_scope_placeholder_conditions(tail)
    tail = strip_empty_where_boolean_groups(tail)
    tail = normalize_sql_identifier_quotes(tail)
    if not tail:
        return ''

    rendered = "SELECT\n" + ",\n".join(select_items) + "\n" + tail
    for condition in extra_conditions or []:
        rendered = append_sql_filter_condition(rendered, condition).rstrip(';')

    group_expressions = [
        normalized_map[field]
        for field in ordered_unique_upper(group_fields or [])
        if field in normalized_map
    ]
    if group_expressions:
        rendered = append_group_by_clause(rendered, group_expressions)
    else:
        rendered = strip_sql_statement_semicolon(rendered)
    return strip_sql_statement_semicolon(rendered)


def indent_sql(sql_text, prefix):
    """按行缩进 SQL 片段。"""
    return '\n'.join(f"{prefix}{line}" if line.strip() else line for line in (sql_text or '').splitlines())


def append_having_conditions(sql_text, having_conditions):
    """在 SELECT 上追加 HAVING 条件，保留 ORDER/LIMIT 等后续子句位置。"""
    conditions = [condition.strip().rstrip(';') for condition in (having_conditions or []) if condition and condition.strip()]
    if not sql_text or not conditions:
        return sql_text
    sql = strip_sql_statement_semicolon(sql_text)
    condition_sql = ' AND '.join(conditions)
    select_span = find_top_level_select_span(sql)
    if not select_span:
        return sql_text
    from_start = find_top_level_keyword(sql, select_span[0], (r'\bFROM\b',))
    if from_start == -1:
        return sql_text
    having_start = find_top_level_keyword(sql, from_start + len('FROM'), (r'\bHAVING\b',))
    insert_at = find_top_level_keyword(
        sql,
        from_start + len('FROM'),
        (r'\bORDER\s+BY\b', r'\bLIMIT\b', r'\bOFFSET\b'),
    )
    if having_start != -1:
        if insert_at == -1:
            return f"{sql} AND {condition_sql}"
        return f"{sql[:insert_at].rstrip()} AND {condition_sql} {sql[insert_at:].lstrip()}"
    if insert_at == -1:
        return f"{sql}\nHAVING {condition_sql}"
    return f"{sql[:insert_at].rstrip()}\nHAVING {condition_sql}\n{sql[insert_at:].lstrip()}"


def is_current_batch_snapshot_max_condition(condition, source_table, source_sql, source_alias=None):
    """识别由当前批次常量快照产生的 MAX(SNAPSHOT_AT) 过滤，可在反推 HDW 时消解。"""
    if not condition or not source_table or not source_sql:
        return False
    normalized = re.sub(r'\s+', ' ', strip_sql_line_comments(condition)).strip().upper()
    if 'SNAPSHOT_AT' not in normalized or not re.search(r'\bSELECT\s+MAX\s*\(\s*SNAPSHOT_AT\s*\)', normalized):
        return False
    if normalize_sql_identifier(source_table) not in normalized:
        return False

    snapshot_expression = project_expression_through_extract_sql(
        'SNAPSHOT_AT',
        source_table,
        source_sql,
        upstream_alias=source_alias or source_table,
    )
    snapshot_expression = strip_balanced_outer_parentheses((snapshot_expression or '').strip())
    snapshot_expression = re.sub(r'\s+', ' ', snapshot_expression).strip().upper()
    return bool(re.fullmatch(
        r'(?:NOW|WNBI_NOW|CLOCK_TIMESTAMP)\s*\(\s*\)|CURRENT_TIMESTAMP(?:\s*\(\s*\))?',
        snapshot_expression,
        re.IGNORECASE,
    ))


def build_projected_derived_dws_join_select(
    derived_select_sql,
    extract_logic,
    datafactory_source_map=None,
    force_refresh_datafactory_dependencies=False,
    refresh_context=None,
):
    """把 DWS 派生聚合子查询投影成 HDW 派生子查询。"""
    source_table = extract_source_table_from_select(derived_select_sql)
    if not source_table:
        return ''
    source_alias = extract_source_table_alias_from_select(derived_select_sql, source_table) or source_table
    source_mapping = (extract_logic or {}).get(source_table.upper(), {})
    source_target_table = source_mapping.get('target_table') or source_table
    source_sql = source_mapping.get('source_sql', '')
    if not source_sql:
        datafactory_table, datafactory_sql, _source_map = resolve_datafactory_source_sql_for_hdw_table(
            source_table,
            datafactory_source_map=datafactory_source_map,
            force_refresh=force_refresh_datafactory_dependencies,
            refresh_context=refresh_context,
        )
        if datafactory_sql:
            source_target_table = datafactory_table or source_target_table
            source_sql = datafactory_sql
    if not source_sql:
        return ''

    expression_map = extract_select_expression_map_from_select(derived_select_sql)
    if not expression_map:
        return ''

    projected_map = {}
    for field, expression in expression_map.items():
        projected = project_expression_through_extract_sql(
            expression,
            source_target_table,
            source_sql,
            upstream_alias=source_alias,
        )
        projected = simplify_metric_case_conditions(projected)
        projected = simplify_redundant_expression_parentheses(projected)
        if (
            not projected
            or expression_has_qualifier(projected, source_target_table)
            or expression_has_qualifier(projected, source_table)
            or expression_has_qualifier(projected, source_alias)
        ):
            return ''
        projected_map[field.upper()] = projected

    source_probe = ' '.join(projected_map.values())
    source_select = find_source_select_for_projected_expression(
        source_sql,
        source_target_table,
        source_probe,
        allow_temp_source_inlining=True,
    )
    if not source_select:
        return ''

    projected_conditions = []
    for raw_condition in extract_top_level_where_conditions_from_select(derived_select_sql):
        if contains_increment_filter_condition(raw_condition) or contains_query_scope_filter_condition(raw_condition):
            continue
        if is_current_batch_snapshot_max_condition(raw_condition, source_target_table, source_sql, source_alias):
            continue
        projected_condition = project_expression_through_extract_sql(
            raw_condition,
            source_target_table,
            source_sql,
            upstream_alias=source_alias,
        )
        projected_condition = simplify_metric_case_conditions(projected_condition)
        projected_condition = simplify_redundant_expression_parentheses(projected_condition)
        if (
            not projected_condition
            or expression_has_qualifier(projected_condition, source_target_table)
            or expression_has_qualifier(projected_condition, source_table)
            or expression_has_qualifier(projected_condition, source_alias)
        ):
            return ''
        projected_conditions.append(projected_condition)

    projected_having_conditions = []
    having_sql = top_level_clause_body(
        extract_select_from_source_sql(derived_select_sql),
        r'\bHAVING\b',
        (r'\bORDER\s+BY\b', r'\bLIMIT\b', r'\bOFFSET\b', r';'),
    )
    for raw_having_condition in split_top_level_and_conditions(having_sql):
        projected_having = project_expression_through_extract_sql(
            raw_having_condition,
            source_target_table,
            source_sql,
            upstream_alias=source_alias,
        )
        projected_having = simplify_metric_case_conditions(projected_having)
        projected_having = simplify_redundant_expression_parentheses(projected_having)
        if (
            not projected_having
            or expression_has_qualifier(projected_having, source_target_table)
            or expression_has_qualifier(projected_having, source_table)
            or expression_has_qualifier(projected_having, source_alias)
        ):
            return ''
        projected_having_conditions.append(projected_having)

    rendered = render_projected_select_from_source_select(
        source_select,
        projected_map,
        group_fields=resolve_group_by_output_fields(derived_select_sql, expression_map),
        extra_conditions=projected_conditions,
    )
    return append_having_conditions(rendered, projected_having_conditions)


def build_derived_hdw_source_select_via_projection_cte(
    derived_select_sql,
    extract_logic,
    datafactory_source_map=None,
    force_refresh_datafactory_dependencies=False,
    refresh_context=None,
):
    """把 HDW 派生子查询改写到可追溯的 ODS 字段血缘 CTE 上。"""
    source_table = extract_source_table_from_select(derived_select_sql)
    if not source_table:
        return ''
    source_alias = extract_source_table_alias_from_select(derived_select_sql, source_table) or source_table
    source_info = resolve_hdw_alias_projection_source(
        source_table,
        {source_table.upper(): source_table.upper(), source_alias.upper(): source_table.upper()},
        '',
        '',
        extract_logic,
        datafactory_source_map=datafactory_source_map,
        force_refresh_datafactory_dependencies=force_refresh_datafactory_dependencies,
        refresh_context=refresh_context,
    )
    source_sql = source_info.get('source_sql', '')
    source_target_table = source_info.get('source_target_table', '')
    if not source_sql or not source_target_table:
        return ''

    source_qualifiers = {source_table.upper(), source_alias.upper()}
    required_fields = ordered_unique_upper(
        field
        for qualifier, field in re.findall(
            r'\b([A-Z_][A-Z0-9_]*)\.([A-Z_][A-Z0-9_]*)\b',
            derived_select_sql or '',
            re.IGNORECASE,
        )
        if qualifier.upper() in source_qualifiers
    )
    source_select = build_projection_source_select_for_hdw_table(
        source_sql,
        source_target_table,
        required_fields=required_fields,
        datafactory_source_map=datafactory_source_map,
        force_refresh_datafactory_dependencies=force_refresh_datafactory_dependencies,
        refresh_context=refresh_context,
    )
    if not source_select:
        return ''
    support_cte_defs, final_select = split_cte_prefixed_select(source_select)
    if not final_select:
        return ''

    cleaned_derived_select = drop_unused_left_joins_for_select_outputs(derived_select_sql)
    rewritten_select = replace_temp_source_with_derived_select(
        cleaned_derived_select,
        {
            'table': source_table.upper(),
            'alias': source_alias.upper(),
        },
        final_select,
    )
    if not rewritten_select:
        return ''
    rewritten_select = strip_sql_statement_semicolon(rewritten_select)
    if support_cte_defs:
        return "WITH " + ",\n".join(support_cte_defs) + "\n" + rewritten_select
    return rewritten_select


def build_hdw_query_with_projected_derived_from_and_joins(
    layer_select_sql,
    hdw_measure_expression,
    extract_logic,
    value_alias='HDW_VALUE',
):
    """支持 DWS 顶层 FROM 和 JOIN 均为派生子查询时反推 HDW。"""
    main_derived_select, main_alias = extract_top_level_derived_from_select(layer_select_sql)
    if not main_derived_select or not main_alias:
        return ''
    if not expression_has_qualifier(hdw_measure_expression, main_alias):
        return ''

    span = find_select_clause_span(layer_select_sql)
    if not span:
        return ''
    derived_joins = []
    for start, end in iter_top_level_join_spans(layer_select_sql, span[1]):
        parsed = parse_top_level_derived_join(layer_select_sql[start:end])
        if parsed and expression_has_qualifier(hdw_measure_expression, parsed['alias']):
            derived_joins.append(parsed)
    if not derived_joins:
        return ''

    allowed_aliases = {main_alias.upper(), *(join['alias'].upper() for join in derived_joins)}
    if set(extract_expression_qualifiers(hdw_measure_expression)).difference(allowed_aliases):
        return ''

    main_select = build_projected_derived_dws_join_select(main_derived_select, extract_logic)
    if not main_select:
        return ''

    output_expression = hdw_measure_expression
    if str(value_alias or '').upper() in {'HDW_VALUE', 'ODS_VALUE'}:
        output_expression = normalize_target_value_numeric_comparisons(output_expression)
        output_expression = simplify_redundant_expression_parentheses(output_expression)

    hdw_query = (
        f"SELECT {strip_balanced_outer_parentheses(output_expression)} {value_alias}\n"
        "FROM (\n"
        f"{indent_sql(strip_sql_statement_semicolon(main_select), '    ')}\n"
        f") {main_alias}"
    )

    for derived_join in derived_joins:
        derived_select = build_projected_derived_dws_join_select(
            derived_join['select_sql'],
            extract_logic,
        )
        if not derived_select:
            return ''
        if not derived_join['on_conditions']:
            return ''
        join_lines = [
            f"{derived_join['join_type']} (",
            indent_sql(strip_sql_statement_semicolon(derived_select), '    '),
            f") {derived_join['alias']}",
            f"  ON {derived_join['on_conditions'][0]}",
        ]
        for condition in derived_join['on_conditions'][1:]:
            join_lines.append(f" AND {condition}")
        hdw_query = f"{hdw_query}\n" + "\n".join(join_lines)

    return strip_sql_statement_semicolon(hdw_query) + ";"


def insert_join_clause_before_where(sql_text, join_clause):
    """把 JOIN 片段插入到主查询顶层 WHERE/GROUP/ORDER 之前。"""
    if not sql_text or not join_clause:
        return sql_text
    sql = sql_text.strip().rstrip(';')
    select_span = find_top_level_select_span(sql)
    if not select_span:
        return sql_text
    from_start = find_top_level_keyword(sql, select_span[0], (r'\bFROM\b',))
    if from_start == -1:
        return sql_text
    insert_at = find_top_level_keyword(
        sql,
        from_start + len('FROM'),
        (r'\bWHERE\b', r'\bGROUP\s+BY\b', r'\bHAVING\b', r'\bORDER\s+BY\b', r'\bLIMIT\b'),
    )
    if insert_at == -1:
        return f"{sql}\n{join_clause};"
    return f"{sql[:insert_at].rstrip()}\n{join_clause}\n{sql[insert_at:].lstrip()};"


def build_hdw_query_with_projected_derived_dws_joins(
    dws_sql,
    dws_table,
    dws_source_sql,
    dws_calc_alias,
    hdw_measure_expression,
    extract_logic,
):
    """支持 DWS 层度量引用顶层 DWS 派生聚合 JOIN 的 HDW 生成。"""
    layer_select_sql = extract_select_from_source_sql(strip_sql_line_comments(dws_sql or ''))
    if not layer_select_sql or not hdw_measure_expression:
        return ''
    span = find_select_clause_span(layer_select_sql)
    if not span:
        return ''

    derived_from_query = build_hdw_query_with_projected_derived_from_and_joins(
        layer_select_sql,
        hdw_measure_expression,
        extract_logic,
    )
    if derived_from_query:
        return derived_from_query

    derived_joins = []
    for start, end in iter_top_level_join_spans(layer_select_sql, span[1]):
        parsed = parse_top_level_derived_join(layer_select_sql[start:end])
        if parsed and expression_has_qualifier(hdw_measure_expression, parsed['alias']):
            derived_joins.append(parsed)
    if not derived_joins:
        return ''

    derived_aliases = [join['alias'] for join in derived_joins]
    main_probe = build_qualified_ref_probe_expression(
        hdw_measure_expression,
        excluded_qualifiers=derived_aliases,
    )
    if not main_probe:
        main_probe = build_main_probe_expression_for_derived_join_context(
            layer_select_sql,
            derived_aliases,
            (dws_calc_alias, dws_table),
        )
        if main_probe:
            main_probe = project_expression_through_extract_sql(
                main_probe,
                dws_table,
                dws_source_sql,
                upstream_alias=dws_calc_alias,
            )
            main_probe = simplify_metric_case_conditions(main_probe)
            main_probe = simplify_redundant_expression_parentheses(main_probe)
    if not main_probe:
        return ''

    source_select_sql = find_source_select_for_projected_expression(
        dws_source_sql,
        dws_table,
        main_probe,
        allow_temp_source_inlining=True,
    )
    if not source_select_sql:
        return ''

    hdw_query = render_metric_sql_from_source_select(
        source_select_sql,
        hdw_measure_expression,
        'HDW_VALUE',
        strip_grouping=True,
        strip_query_scope_filters=True,
    )
    if not hdw_query:
        return ''

    for derived_join in derived_joins:
        derived_select = build_projected_derived_dws_join_select(
            derived_join['select_sql'],
            extract_logic,
        )
        if not derived_select:
            return ''
        join_conditions = []
        for raw_condition in derived_join['on_conditions']:
            projected_condition = project_expression_through_extract_sql(
                raw_condition,
                dws_table,
                dws_source_sql,
                upstream_alias=dws_calc_alias,
            )
            projected_condition = simplify_metric_case_conditions(projected_condition)
            projected_condition = simplify_redundant_expression_parentheses(projected_condition)
            if (
                not projected_condition
                or expression_has_qualifier(projected_condition, dws_table)
                or expression_has_qualifier(projected_condition, dws_calc_alias)
            ):
                return ''
            join_conditions.append(projected_condition)
        if not join_conditions:
            return ''
        join_lines = [
            f"{derived_join['join_type']} (",
            *[f"    {line}" for line in strip_sql_statement_semicolon(derived_select).splitlines()],
            f") {derived_join['alias']}",
            f"  ON {join_conditions[0]}",
        ]
        for condition in join_conditions[1:]:
            join_lines.append(f" AND {condition}")
        hdw_query = insert_join_clause_before_where(hdw_query, "\n".join(join_lines))
    return hdw_query


def split_cte_prefixed_select(source_select_sql):
    """拆分 WITH 前缀和最终 SELECT，便于把单表链路包装成字段血缘 CTE。"""
    sql_text = strip_sql_statement_semicolon(source_select_sql or '')
    if not sql_text:
        return [], ''
    select_span = find_top_level_select_span(sql_text)
    if not select_span:
        return [], ''
    prefix = sql_text[:select_span[0]].strip()
    final_select = strip_sql_statement_semicolon(sql_text[select_span[0]:])
    if not prefix:
        return [], final_select
    if not re.match(r'(?is)^WITH\b', prefix):
        return [], sql_text
    cte_defs = re.sub(r'(?is)^WITH\b', '', prefix, count=1).strip().rstrip(',').strip()
    return ([cte_defs] if cte_defs else []), final_select


def project_metric_expression_to_final_cte_fields(source_select_sql, metric_expression):
    """把 CTE 内部来源字段改写为最终 SELECT 可见的 CTE 输出字段。"""
    cte_selects, final_select = extract_top_level_cte_selects(source_select_sql)
    if not cte_selects or not final_select or not metric_expression:
        return metric_expression

    final_source_table = extract_source_table_from_select(final_select)
    if not final_source_table:
        return metric_expression
    final_source_key = normalize_sql_identifier(final_source_table)
    final_source_select = cte_selects.get(final_source_key)
    if not final_source_select:
        return metric_expression
    final_source_alias = (
        extract_source_table_alias_from_select(final_select, final_source_table)
        or final_source_table
    )

    expression_map = extract_select_expression_map_from_select(final_source_select)
    if not expression_map:
        return metric_expression

    _alias_to_table, table_to_alias = extract_table_alias_map(final_source_select)
    ref_replacements = {}
    for output_field, source_expression in expression_map.items():
        variants = ordered_unique(
            strip_balanced_outer_parentheses(variant)
            for variant in (
                source_expression,
                normalize_expression_aliases(source_expression, table_to_alias),
            )
            if variant
        )
        for variant in variants:
            field_ref = parse_simple_field_reference(variant)
            if not field_ref:
                continue
            qualifier, field = field_ref
            if qualifier:
                ref_replacements[f"{qualifier}.{field}"] = f"{final_source_alias}.{output_field}"

    if not ref_replacements:
        return metric_expression

    result = metric_expression
    for source_ref, final_ref in sorted(ref_replacements.items(), key=lambda item: len(item[0]), reverse=True):
        result = re.sub(
            rf'\b{re.escape(source_ref)}\b',
            final_ref,
            result,
            flags=re.IGNORECASE,
        )
    return result


def project_metric_expression_through_cte_layers(source_select_sql, metric_expression):
    """把度量表达式里的深层源字段，逐层改写成最终 CTE 可见别名。

    背景（2026-10-22 实测，ET_QCTAG_RESUS 的 ODS 层）：
      度量表达式 `COUNT(DISTINCT CYCLE_EMERGENCY_RESCUE_STATUS.CYCLE_EMERGENCY_RESCUE_STATUS_ID)`
      里引用的是 ODS 物理表，但旧 DF 链路把它经多层临时表接力：
        rs.cycle_emergency_rescue_status_id → CAST(... AS VARCHAR) AS ET_RESUS_ID
          → tmp_et_qctag_resus_main → tmp_et_qctag_resus_99_final → public.ET_QCTAG_RESUS
      最终 CTE 只暴露 `ET_RESUS_ID`，原字段名已不可见。

      project_metric_expression_to_final_cte_fields 只处理「最终 SELECT 的直接源 CTE」，
      看不穿多层接力。这里沿 CTE 依赖链逐层上溯，直到找到承载该字段的那一层。

    做法：对每层 CTE 建「输出列 ← 源字段引用」映射，反向查找度量表达式里的
    源字段引用；命中即改写成该层 CTE 的可见别名 + 输出列名。
    """
    if not source_select_sql or not metric_expression:
        return metric_expression
    cte_selects, final_select = extract_top_level_cte_selects(source_select_sql)
    if not cte_selects or not final_select:
        return metric_expression

    final_source_table = extract_source_table_from_select(final_select)
    if not final_source_table:
        return metric_expression
    final_source_key = normalize_sql_identifier(final_source_table)
    # 最终 ODS SQL 里 CTE 会以「表名 + 同名别名」的形式出现在顶层 FROM
    # （render_projected_select_from_source_select 里的 normalize_from_join_aliases_to_table_names），
    # 所以可见别名是 CTE 名本身，而不是最终 SELECT 里的短别名。
    final_source_alias = final_source_key

    # 自底向上建立「源字段引用 → 上一层可见引用」映射。
    # 每层 CTE：输出列 ← 源表达式；源表达式要么来自物理表（链路起点），
    # 要么来自上游 CTE（继续上溯）。最终把 物理表.字段 一路映射到 最终别名.输出列。
    # 只保留**能通向最终 CTE** 的那条链，避免旁支 CTE（同样输出 ET_RESUS_ID）干扰。
    # 同一上游被多层引用时，取**离最终 CTE 最近**的那层 —— 它的输出列才是最终可见的。
    final_cte_names = {final_source_key}
    distance = {final_source_key: 0}
    pending = [final_source_key]
    while pending:
        key = pending.pop()
        cte_select = cte_selects.get(key)
        if not cte_select:
            continue
        for referenced in extract_source_tables_from_sql(cte_select):
            ref_key = normalize_sql_identifier(referenced)
            if ref_key in cte_selects and ref_key not in distance:
                distance[ref_key] = distance[key] + 1
                final_cte_names.add(ref_key)
                pending.append(ref_key)

    # mapping: (上游限定符, 字段) → (下一层 CTE, 下一层输出列)
    # 关键：**从引用方的角度建**。若本层（最终层）引用了上游 X 的某列，
    # 记录 X.列 → (本层, 本层的输出列)。
    # 同一上游被多层引用时，优先取**离最终层最近**的那层 —— 它的输出列才是最终可见的。
    mapping = {}
    for cte_key in sorted(final_cte_names, key=lambda name: distance.get(name, 99)):
        cte_select = cte_selects.get(cte_key)
        if not cte_select:
            continue
        expression_map = extract_select_expression_map_from_select(cte_select)
        if not expression_map:
            continue
        _alias_to_table, table_to_alias = extract_table_alias_map(cte_select)
        # 本层里被引用的上游 CTE（限定符 → CTE 名）
        upstream_alias_to_cte = {}
        for alias, table in _alias_to_table.items():
            table_key = normalize_sql_identifier(table)
            if table_key in cte_selects:
                upstream_alias_to_cte[alias.upper()] = table_key
        for output_field, source_expression in expression_map.items():
            for variant in ordered_unique(
                strip_balanced_outer_parentheses(item)
                for item in (
                    source_expression,
                    normalize_expression_aliases(source_expression, table_to_alias),
                )
            ):
                field_ref = parse_simple_field_reference(variant)
                if not field_ref:
                    continue
                qualifier, field = field_ref
                if not qualifier:
                    continue
                upstream_cte = upstream_alias_to_cte.get(qualifier.upper())
                if upstream_cte:
                    # 源来自上游 CTE：映射到上游 CTE 的同名输出列
                    # 键用「上游 CTE 名.字段」，与别名无关，便于跨层匹配
                    mapping.setdefault(
                        f'{upstream_cte.upper()}.{field.upper()}',
                        (cte_key, output_field),
                    )
                elif normalize_sql_identifier(qualifier) in final_cte_names:
                    continue
                else:
                    # 源是物理表：这一层就是它最终的落点
                    mapping.setdefault(
                        f'{qualifier.upper()}.{field.upper()}',
                        (cte_key, output_field),
                    )
                break

    result = metric_expression
    # 最终 SELECT 输出的列名（HDW 表的字段名体系与之一致）
    final_output_fields = {
        field.upper()
        for field in (extract_select_expression_map_from_select(final_select) or {})
    }
    # 旁支 CTE（如 02_CPR）虽然不被最终层直接引用，但它的输出列若与最终层同名列
    # 同源（都来自 MAIN），也应能拉回最终层。这里为所有可达 CTE 补一条
    # 「CTE名.同名列 → (最终层, 同名列)」的映射。
    for cte_key in final_cte_names:
        if normalize_sql_identifier(cte_key) == final_source_key:
            continue
        cte_select = cte_selects.get(cte_key)
        if not cte_select:
            continue
        for output_field in (extract_select_expression_map_from_select(cte_select) or {}):
            upper_field = output_field.upper()
            if upper_field not in final_output_fields:
                continue
            mapping.setdefault(
                f'{cte_key.upper()}.{upper_field}',
                (final_source_key, output_field),
            )
    for _ in range(8):
        changed = False
        for match in list(re.finditer(
                r'\b([A-Za-z_][A-Za-z0-9_]*)\s*\.\s*([A-Za-z_][A-Za-z0-9_]*)',
                mask_sql_string_literals(result),
        )):
            qualifier = match.group(1).upper()
            field = match.group(2).upper()
            hit = mapping.get(f'{qualifier}.{field}')
            if not hit:
                # 兜底：限定符是「目标表名」这类表级限定符（如 ET_QCTAG_TRAUMA.字段），
                # 而最终 CTE 恰好输出同名列 —— 直接改写成最终可见别名 + 该列。
                if (
                    qualifier not in final_cte_names
                    and normalize_sql_identifier(qualifier) != final_source_key
                    and field in final_output_fields
                ):
                    hit = (final_source_key, field)
                else:
                    continue
            next_cte, next_field = hit
            next_alias = final_source_alias if normalize_sql_identifier(next_cte) == final_source_key else next_cte
            pattern = re.compile(
                rf'\b{re.escape(match.group(1))}\s*\.\s*{re.escape(match.group(2))}\b',
                re.IGNORECASE,
            )
            result = pattern.sub(f'{next_alias}.{next_field}', result)
            changed = True
        if not changed:
            break
    return result


def sql_performance_optimization_enabled(db_config=None):
    """生成后 SQL 性能优化开关，默认启用。"""
    config = db_config if db_config is not None else CURRENT_DB_CONFIG
    return parse_bool_config((config or {}).get('optimize_generated_sql'), default=True)


def find_cte_closing_parenthesis(sql_text, open_index):
    """查找 CTE 的结束括号，兼容 CTE 体内异常正则片段导致的括号失衡。"""
    close_index = find_matching_parenthesis(sql_text, open_index)
    if close_index != -1:
        next_index = skip_sql_gap(sql_text, close_index + 1)
        if (
            next_index >= len(sql_text)
            or sql_text[next_index] == ','
            or re.match(r'\bSELECT\b', sql_text[next_index:], re.IGNORECASE)
        ):
            return close_index

    for match in re.finditer(r'(?m)^[ \t]*\)', sql_text[open_index + 1:]):
        candidate = open_index + 1 + match.end() - 1
        next_index = skip_sql_gap(sql_text, candidate + 1)
        if next_index >= len(sql_text):
            return candidate
        if sql_text[next_index] == ',':
            after_comma = skip_sql_gap(sql_text, next_index + 1)
            if re.match(r'[A-Z_][A-Z0-9_]*\s+AS\s*\(', sql_text[after_comma:], re.IGNORECASE):
                return candidate
            continue
        if re.match(r'\bSELECT\b', sql_text[next_index:], re.IGNORECASE):
            return candidate
    return -1


def extract_top_level_cte_selects(sql_text):
    """解析顶层 WITH CTE，返回 name -> SELECT 和最终 SELECT。"""
    sql = strip_sql_statement_semicolon(sql_text or '')
    if not sql:
        return {}, ''

    cursor = skip_sql_gap(sql, 0)
    if not re.match(r'\bWITH\b', sql[cursor:], re.IGNORECASE):
        return {}, ''
    cursor = skip_sql_gap(sql, cursor + len('WITH'))
    if re.match(r'\bRECURSIVE\b', sql[cursor:], re.IGNORECASE):
        cursor = skip_sql_gap(sql, cursor + len('RECURSIVE'))

    cte_selects = {}
    while cursor < len(sql):
        match = re.match(r'([A-Z_][A-Z0-9_]*)\s+AS\s*\(', sql[cursor:], re.IGNORECASE)
        if not match:
            break
        cte_name = normalize_sql_identifier(match.group(1))
        open_index = cursor + match.end() - 1
        close_index = find_cte_closing_parenthesis(sql, open_index)
        if close_index == -1:
            return {}, ''
        cte_selects[cte_name] = sql[open_index + 1:close_index].strip()
        cursor = skip_sql_gap(sql, close_index + 1)
        if cursor < len(sql) and sql[cursor] == ',':
            cursor = skip_sql_gap(sql, cursor + 1)
            continue
        break

    final_select = sql[skip_sql_gap(sql, cursor):].strip()
    if not final_select or not re.match(r'\bSELECT\b', final_select, re.IGNORECASE):
        return cte_selects, ''
    return cte_selects, final_select


def collect_top_level_cte_spans(sql_text):
    """返回顶层 WITH 的 [(cte_name, open_paren_index, close_paren_index)]。"""
    sql = strip_sql_statement_semicolon(sql_text or '')
    if not sql:
        return []
    cursor = skip_sql_gap(sql, 0)
    if not re.match(r'\bWITH\b', sql[cursor:], re.IGNORECASE):
        return []
    cursor = skip_sql_gap(sql, cursor + len('WITH'))
    if re.match(r'\bRECURSIVE\b', sql[cursor:], re.IGNORECASE):
        cursor = skip_sql_gap(sql, cursor + len('RECURSIVE'))

    spans = []
    while cursor < len(sql):
        match = re.match(r'([A-Z_][A-Z0-9_]*)\s+AS\s*\(', sql[cursor:], re.IGNORECASE)
        if not match:
            break
        cte_name = normalize_sql_identifier(match.group(1))
        open_index = cursor + match.end() - 1
        close_index = find_cte_closing_parenthesis(sql, open_index)
        if close_index == -1:
            break
        spans.append((cte_name, open_index, close_index))
        cursor = skip_sql_gap(sql, close_index + 1)
        if cursor < len(sql) and sql[cursor] == ',':
            cursor = skip_sql_gap(sql, cursor + 1)
            continue
        break
    return spans


def split_top_level_union_branches(select_sql):
    """按顶层 UNION / UNION ALL 拆分，返回 (operators, branches)。"""
    span = find_select_clause_span(select_sql)
    if not span:
        return [], []
    operators = []
    branches = []
    cursor = 0
    scan_from = span[1]
    while True:
        index = find_top_level_keyword(select_sql, scan_from, (r'\bUNION\b',))
        if index == -1:
            break
        branches.append(select_sql[cursor:index].strip())
        after_union = skip_sql_gap(select_sql, index + len('UNION'))
        if re.match(r'\bALL\b', select_sql[after_union:], re.IGNORECASE):
            operators.append('UNION ALL')
            next_start = after_union + len('ALL')
        else:
            operators.append('UNION')
            next_start = index + len('UNION')
        cursor = next_start
        scan_from = skip_sql_gap(select_sql, next_start)
    branches.append(select_sql[cursor:].strip())
    return operators, branches


def union_branch_projection_signature(branch_sql):
    """归一化分支投影，用于判断所有 UNION 分支是否同构。"""
    clause = extract_select_clause(branch_sql)
    return re.sub(r'\s+', ' ', clause or '').strip().lower()


def union_branch_first_source(branch_sql):
    """分支 FROM 的首张表名。"""
    return normalize_sql_identifier(extract_source_table_from_select(branch_sql) or '')


def union_branch_has_top_level_filter(branch_sql):
    """分支顶层是否存在 WHERE/GROUP BY/HAVING/LIMIT/ORDER BY 或非 LEFT JOIN。"""
    span = find_select_clause_span(branch_sql)
    if not span:
        return True
    if find_top_level_keyword(
        branch_sql,
        span[1],
        (r'\bWHERE\b', r'\bGROUP\s+BY\b', r'\bHAVING\b', r'\bLIMIT\b', r'\bORDER\s+BY\b'),
    ) != -1:
        return True
    for start, end in iter_top_level_join_spans(branch_sql, span[1]):
        join_sql = branch_sql[start:end].lstrip()
        if not re.match(r'(?i)^LEFT\s+(?:OUTER\s+)?JOIN\b', join_sql):
            return True
    return False


def collapse_unrestricted_union_main_ctes(sql_text):
    """折叠旧 DF 增量并集主表 CTE：首段无过滤时，UNION 去重后等价于首段。

    只在可验证事实成立时折叠：顶层 UNION（非 UNION ALL）、所有分支投影一致、
    所有分支 FROM 首表相同、首段无 WHERE/GROUP BY 且只有 LEFT JOIN。
    不依赖“是否剥离过增量条件”的标记，避免漏标记导致误折叠。
    """
    if not sql_text or not sql_performance_optimization_enabled(CURRENT_DB_CONFIG):
        return sql_text
    spans = collect_top_level_cte_spans(sql_text)
    if not spans:
        return sql_text

    collapsed = 0
    updated = sql_text
    for cte_name, open_index, close_index in reversed(spans):
        if not cte_name.upper().endswith('_MAIN'):
            continue
        body = updated[open_index + 1:close_index]
        operators, branches = split_top_level_union_branches(body)
        if len(branches) < 2 or any(operator != 'UNION' for operator in operators):
            continue
        first_branch = branches[0]
        if union_branch_has_top_level_filter(first_branch):
            continue
        signature = union_branch_projection_signature(first_branch)
        first_source = union_branch_first_source(first_branch)
        if not signature or not first_source:
            continue
        if any(
            union_branch_projection_signature(branch) != signature
            or union_branch_first_source(branch) != first_source
            for branch in branches[1:]
        ):
            continue
        updated = updated[:open_index + 1] + "\n" + first_branch + "\n" + updated[close_index:]
        collapsed += 1
    if collapsed:
        print(f"  ✅ ODS 主表 CTE 已折叠 {collapsed} 组冗余增量并集（首段无过滤时等价于并集）")
    return updated


def extract_flag_count_metric(final_select_sql):
    """识别 SUM(CASE WHEN flag='命中值' THEN 1 ... THEN 0) 指标表达式。"""
    expression_map = extract_select_expression_map_from_select(final_select_sql)
    metric_expression = expression_map.get('ODS_VALUE') or expression_map.get('HDW_VALUE') or ''
    if not metric_expression and expression_map:
        metric_expression = next(iter(expression_map.values()))
    match = re.search(
        r'\bSUM\s*\(\s*CASE\s+WHEN\s+'
        r'(?:[A-Z_][A-Z0-9_]*\.)?([A-Z_][A-Z0-9_]*)\s*=\s*('
        r"'(?:''|[^'])*'|\"(?:\"\"|[^\"])*\")\s+THEN\s+1\b",
        metric_expression or '',
        re.IGNORECASE | re.DOTALL,
    )
    if not match:
        return '', ''
    return normalize_sql_identifier(match.group(1)), match.group(2).strip()


def literal_or_empty(expression):
    expr = (expression or '').strip()
    return expr if re.fullmatch(r"'(?:''|[^'])*'|\"(?:\"\"|[^\"])*\"|[0-9]+(?:\.[0-9]+)?", expr) else ''


def resolve_dedup_key_expression(field, final_map, main_map, full_sql):
    """从 FINAL 或 MAIN CTE 中解析去重键表达式。"""
    field = normalize_sql_identifier(field)
    if final_map.get(field):
        return final_map[field]
    main_expression = main_map.get(field)
    literal = literal_or_empty(main_expression)
    if literal:
        return literal
    literal_match = re.search(
        rf"(?:\b[A-Z_][A-Z0-9_]*\.{re.escape(field)}\s*=\s*(?P<right>'(?:''|[^'])*'|\"(?:\"\"|[^\"])*\")|"
        rf"(?P<left>'(?:''|[^'])*'|\"(?:\"\"|[^\"])*\")\s*=\s*\b[A-Z_][A-Z0-9_]*\.{re.escape(field)})",
        full_sql or '',
        re.IGNORECASE,
    )
    if literal_match:
        return (literal_match.group('right') or literal_match.group('left') or '').strip()
    return ''


def prune_select_tail_for_required_aliases(select_sql, required_aliases, excluded_cte_names=None):
    """保留 SELECT tail 中必要 JOIN，去掉只为临时链路或未用字段服务的 JOIN。"""
    span = find_select_clause_span(select_sql)
    if not span:
        return ''
    join_spans = iter_top_level_join_spans(select_sql, span[1])
    if not join_spans:
        return select_clause_tail(select_sql)

    required_alias_set = set(ordered_unique_upper(required_aliases or []))
    excluded_names = set(ordered_unique_upper(excluded_cte_names or []))
    pieces = [select_sql[span[1]:join_spans[0][0]].rstrip()]
    for start, end in join_spans:
        join_sql = select_sql[start:end].strip()
        join_alias = parse_top_level_join_alias(join_sql)
        join_upper = join_sql.upper()
        if any(re.search(rf'\b{re.escape(name)}\b', join_upper) for name in excluded_names):
            continue
        if re.search(r'\b(?:TMP|TEMP)_[A-Z0-9_]*\b', join_upper):
            continue
        if join_alias and normalize_sql_identifier(join_alias) in required_alias_set:
            on_start = find_top_level_keyword(join_sql, 0, (r'\bON\b',))
            join_condition_sql = join_sql[on_start:] if on_start != -1 else ''
            join_qualifiers = set(extract_expression_qualifiers(join_condition_sql))
            if join_qualifiers and not join_qualifiers <= required_alias_set:
                continue
            pieces.append(join_sql)

    remainder = select_sql[join_spans[-1][1]:].strip()
    remainder_qualifiers = set(extract_expression_qualifiers(remainder))
    if remainder_qualifiers and not remainder_qualifiers <= required_alias_set:
        return ''
    if remainder:
        pieces.append(remainder)
    return "\n".join(piece for piece in pieces if piece).strip()


def optimize_old_datafactory_flag_cte_to_dedup_count(layer_name, sql_text):
    """把旧 DF 临时 MAIN/FINAL CTE 标记统计压缩成直接 ODS 明细去重统计。"""
    if normalize_sql_identifier(layer_name) != 'ODS' or not sql_text:
        return ''
    cte_selects, final_select = extract_top_level_cte_selects(sql_text)
    if not cte_selects or not final_select:
        return ''

    final_cte_name = next((name for name in cte_selects if name.endswith('_FINAL')), '')
    main_cte_name = next((name for name in cte_selects if name.endswith('_MAIN')), '')
    if not final_cte_name or not main_cte_name:
        return ''

    metric_field, true_literal = extract_flag_count_metric(final_select)
    if not metric_field or not true_literal:
        return ''

    final_cte_select = cte_selects[final_cte_name]
    main_cte_select = cte_selects[main_cte_name]
    final_map = extract_select_expression_map_from_select(final_cte_select)
    main_map = extract_select_expression_map_from_select(main_cte_select)
    flag_expr = final_map.get(metric_field)
    is_del_expr = final_map.get('IS_DEL')
    time_expr = final_map.get('SIGN_AT') or final_map.get('SNAPSHOT_AT') or final_map.get('STAT_AT')
    if not all((flag_expr, is_del_expr, time_expr)):
        return ''

    common_key_fields = [
        field for field in final_map
        if field in main_map and field not in {metric_field, 'IS_DEL', 'SIGN_AT', 'SNAPSHOT_AT', 'STAT_AT'}
    ]
    key_fields = []
    for preferred in ('LIS_QCTAG_SAMPLE_ID', 'SYS_SOID', 'HOSP_SCOPE_SOID'):
        if preferred in common_key_fields or preferred == 'SYS_SOID':
            key_expr = resolve_dedup_key_expression(preferred, final_map, main_map, sql_text)
            if key_expr:
                key_fields.append((preferred, key_expr))
    for field in common_key_fields:
        if field not in {name for name, _expr in key_fields}:
            key_fields.append((field, final_map[field]))
    if not key_fields:
        return ''

    required_expressions = [expr for _field, expr in key_fields] + [flag_expr, is_del_expr, time_expr]
    required_aliases = []
    for expression in required_expressions:
        required_aliases.extend(extract_expression_qualifiers(expression))
    source_tail = prune_select_tail_for_required_aliases(
        final_cte_select,
        required_aliases,
        excluded_cte_names=cte_selects.keys(),
    )
    if not source_tail or not extract_schema_aware_ods_table_refs(source_tail):
        return ''

    dedup_parts = [expr for _field, expr in key_fields]
    dedup_key_expr = "concat_ws(chr(31), " + ", ".join(dedup_parts) + ")"
    optimized = f"""-- ===== {normalize_sql_identifier(layer_name)} 层计算 SQL =====
-- SQL性能优化：旧 DataFactory 临时表 MAIN/FINAL 链路压缩为按 HDW 主键去重统计
WITH DEDUP_DATA AS (
SELECT
    {dedup_key_expr} AS dedup_key,
    {flag_expr} AS error_flag,
    {is_del_expr} AS is_del,
    {time_expr} AS sign_at
{source_tail}
)
SELECT COUNT(DISTINCT CASE WHEN error_flag = {true_literal} THEN dedup_key END) {normalize_sql_identifier(layer_name)}_VALUE
FROM DEDUP_DATA
WHERE is_del = 0
  AND sign_at BETWEEN @kssj AND @jssj;"""
    return normalize_sql_identifier_quotes(optimized)


_ODS_RESERVED_ALIASES = {
    'ON', 'WHERE', 'GROUP', 'ORDER', 'LEFT', 'RIGHT', 'INNER', 'FULL', 'JOIN',
    'UNION', 'HAVING', 'LIMIT', 'AS', 'SELECT', 'FROM',
}

_ODS_SIMPLE_EQUALITY_RE = re.compile(
    r'^\s*([A-Za-z0-9_]+)\.([A-Za-z0-9_]+)\s*=\s*([A-Za-z0-9_]+)\.([A-Za-z0-9_]+)\s*$'
)


def _ods_qref(alias):
    """匹配 `alias.` 限定引用，避免误命中更长别名或点号前缀。"""
    return rf'(?<![A-Za-z0-9_.]){re.escape(alias)}\.'


def _ods_qualifiers(sql_text):
    """提取表达式中的 `别名.字段` 限定符（先屏蔽字符串字面量）。"""
    masked = mask_sql_string_literals(sql_text or '')
    return {
        qualifier.upper()
        for qualifier in re.findall(r'(?<![A-Za-z0-9_.])([A-Za-z0-9_]+)\.', masked)
    }


def _ods_parse_from(select_sql):
    """解析单条 SELECT 的顶层 FROM 首表，返回 表名/别名/位置。"""
    span = find_select_clause_span(select_sql)
    if not span:
        return None
    from_pos = find_top_level_keyword(select_sql, span[1], (r'\bFROM\b',))
    if from_pos == -1:
        return None
    match = re.match(
        r'\s*FROM\s+([A-Za-z0-9_@$.]+)(?:\s+(?:AS\s+)?([A-Za-z0-9_]+))?',
        select_sql[from_pos:],
        re.IGNORECASE,
    )
    if not match:
        return None
    table = match.group(1)
    alias = match.group(2) or alias_from_table_ref(table)
    if alias.upper() in _ODS_RESERVED_ALIASES:
        alias = alias_from_table_ref(table)
    return {'table': table, 'alias': alias, 'span': span, 'from_pos': from_pos}


def _ods_parse_joins(select_sql, span):
    """解析单条 SELECT 的顶层 JOIN，返回类型/表/别名/ON 条件。"""
    joins = []
    for start, end in iter_top_level_join_spans(select_sql, span[1]):
        join_sql = select_sql[start:end]
        match = re.match(
            r'\s*(?:(LEFT|RIGHT|INNER|FULL)\s+)?JOIN\s+([A-Za-z0-9_@$.]+)'
            r'(?:\s+(?:AS\s+)?([A-Za-z0-9_]+))?',
            join_sql,
            re.IGNORECASE,
        )
        if not match:
            return None
        join_type = (match.group(1) or 'INNER').upper()
        table = match.group(2)
        alias = match.group(3) or alias_from_table_ref(table)
        if alias.upper() in _ODS_RESERVED_ALIASES:
            alias = alias_from_table_ref(table)
        on_pos = find_top_level_keyword(join_sql, 0, (r'\bON\b',))
        conditions = split_top_level_and_conditions(join_sql[on_pos + len('ON'):]) if on_pos != -1 else []
        joins.append({'type': join_type, 'table': table, 'alias': alias, 'conditions': conditions})
    return joins


def _ods_has_top_level_clause(select_sql, span, patterns):
    return find_top_level_keyword(select_sql, span[1], patterns) != -1


def _ods_simple_equalities(conditions, aliases):
    """只接受 `a.x = b.y` 形式且两侧别名在白名单内的等值条件。"""
    aliases = {alias.upper() for alias in aliases}
    result = []
    for condition in conditions:
        match = _ODS_SIMPLE_EQUALITY_RE.match(condition)
        if not match:
            return None
        left_alias, left_column, right_alias, right_column = match.groups()
        if left_alias.upper() not in aliases or right_alias.upper() not in aliases:
            return None
        result.append((left_alias, left_column, right_alias, right_column))
    return result


def _ods_flag_chain_cte_mapping(cte_selects):
    """识别旧 DF 质控链路的 5 个 CTE（同前缀且顺序固定）。"""
    suffixes = ('_00_KEY', '_MAIN', '_01_BASE', '_02_DX', '_99_FINAL')
    names = list(cte_selects)
    if len(names) != len(suffixes):
        return None
    prefix = ''
    mapping = {}
    for name, suffix in zip(names, suffixes):
        if not name.upper().endswith(suffix):
            return None
        current_prefix = name.upper()[:-len(suffix)]
        if not prefix:
            prefix = current_prefix
        elif prefix != current_prefix:
            return None
        mapping[suffix] = name
    return mapping


def _ods_expand_chain_expression(expression, final_map, base_map, main_to_source, final_alias, base_cte_alias, main_alias):
    """把 FINAL/BASE/MAIN 三层限定引用逐层展开为基表字段。"""
    text = expression
    for _ in range(6):
        before = text
        for column, source in final_map.items():
            text = re.sub(
                _ods_qref(final_alias) + re.escape(column) + r'\b',
                lambda match, value=source: f'({value})',
                text,
                flags=re.IGNORECASE,
            )
        for column, source in base_map.items():
            text = re.sub(
                _ods_qref(base_cte_alias) + re.escape(column) + r'\b',
                lambda match, value=source: f'({value})',
                text,
                flags=re.IGNORECASE,
            )
        for column, source in main_to_source.items():
            text = re.sub(
                _ods_qref(main_alias) + re.escape(column) + r'\b',
                lambda match, value=source: value,
                text,
                flags=re.IGNORECASE,
            )
        if text == before:
            break
    return text


def optimize_flag_chain_ods_to_single_base(layer_name, sql_text):
    """把「诊断标记 + 基表回连 + 透传 CTE」的旧 DF 质控链路压缩成简化形态。

    仅处理可证明等价的固定形态：
      _00_KEY  -> 基表投影
      _MAIN    -> 11 段增量并集（投影同构、全部来自 _00_KEY）
      _01_BASE -> _MAIN 按身份列 INNER JOIN 基表
      _02_DX   -> _MAIN 按身份列 INNER JOIN 诊断表，聚合成 flag
      _99_FINAL-> _01_BASE LEFT JOIN _02_DX，补 COALESCE 并透传
      外层      -> SUM(CASE WHEN <flag 条件> THEN 1 ELSE 0 END) + IS_DEL/时间窗过滤

    等价性：最终行集只由 _01_BASE 决定；_01_BASE 的每一行都来自 _00_KEY 按身份列
    回连基表，而 _MAIN 的 11 段并集不改变这个行集（后 10 段都是 _00_KEY 的
    INNER JOIN 子集）。因此可以把 _MAIN 从链路上整体去掉，_02_DX 改为直接读诊断表，
    _01_BASE 的基表回连与 _99_FINAL 的透传合并进最终查询。

    识别不到完整形态、或任何一步不能证明安全时返回空串，调用方保留原 SQL。

    注意：改写会同时去掉 _00_KEY 的机构字典 LEFT JOIN。活跃机构编码唯一时 key 不会重复，
    改写前后值一致；若存在重复活跃 code，旧写法会对同一就诊重复计数，新写法按就诊一次，
    属于修正而非等价——交付前需按 docs/analysis/HSI03032374_1-ODS层SQL精简方案.md 7.3 核对。
    """
    if normalize_sql_identifier(layer_name) != 'ODS' or not sql_text:
        return ''

    cte_selects, final_select = extract_top_level_cte_selects(sql_text)
    mapping = _ods_flag_chain_cte_mapping(cte_selects)
    if not mapping or not final_select:
        return ''
    key_name = mapping['_00_KEY']
    main_name = mapping['_MAIN']
    base_name = mapping['_01_BASE']
    dx_name = mapping['_02_DX']
    final_name = mapping['_99_FINAL']

    # 外层：FROM _99_FINAL + SUM(CASE WHEN ...= '98175' ...) + IS_DEL/时间窗
    outer_from = _ods_parse_from(final_select)
    if not outer_from or outer_from['table'].upper() != final_name.upper():
        return ''
    final_alias = outer_from['alias']
    metric_expression = extract_select_expression_map_from_select(final_select).get('ODS_VALUE', '')
    metric_match = re.match(r'^\s*SUM\s*\(\s*(CASE\b.*?\bEND)\s*\)\s*$', metric_expression, re.IGNORECASE | re.DOTALL)
    if not metric_match:
        return ''
    case_expression = metric_match.group(1)
    case_match = re.match(
        r'^CASE\s+WHEN\s+(.*?)\s+THEN\s+1\s+ELSE\s+0\s+END$',
        case_expression,
        re.IGNORECASE | re.DOTALL,
    )
    if not case_match:
        return ''
    condition_pattern = re.compile(
        rf"^\s*{re.escape(final_alias)}\.([A-Za-z0-9_]+)\s*=\s*('(?:''|[^'])*'|\d+)\s*$",
        re.IGNORECASE,
    )
    flag_conditions = []
    for condition in split_top_level_and_conditions(case_match.group(1)):
        match = condition_pattern.match(condition)
        if not match:
            return ''
        flag_conditions.append((match.group(1).upper(), match.group(2)))
    outer_conditions = extract_top_level_where_conditions_from_select(final_select)
    del_column = ''
    time_column = ''
    for condition in outer_conditions:
        match = re.match(rf"^\s*{re.escape(final_alias)}\.([A-Za-z0-9_]+)\s*=\s*0\s*$", condition, re.IGNORECASE)
        if match:
            del_column = match.group(1).upper()
            continue
        match = re.match(
            rf"^\s*{re.escape(final_alias)}\.([A-Za-z0-9_]+)\s+BETWEEN\s+@kssj\s+AND\s+@jssj\s*$",
            condition,
            re.IGNORECASE,
        )
        if match:
            time_column = match.group(1).upper()
            continue
        return ''
    if not del_column or not time_column:
        return ''

    # _MAIN：只接受「同构投影 + 全部来自 _00_KEY + 无 WHERE/GROUP BY」
    main_select = cte_selects[main_name]
    main_span = find_select_clause_span(main_select)
    if not main_span:
        return ''
    operators, branches = split_top_level_union_branches(main_select)
    if len(branches) < 2 or any(operator != 'UNION' for operator in operators):
        return ''
    if _ods_has_top_level_clause(main_select, main_span, (r'\bWHERE\b', r'\bGROUP\s+BY\b')):
        return ''
    if len({union_branch_projection_signature(branch) for branch in branches}) != 1:
        return ''
    if any(union_branch_first_source(branch).upper() != key_name.upper() for branch in branches):
        return ''
    first_branch = branches[0]
    first_from = _ods_parse_from(first_branch)
    if not first_from or first_from['table'].upper() != key_name.upper():
        return ''
    branch_key_alias = first_from['alias']
    branch_map = extract_select_expression_map_from_select(first_branch)

    # _00_KEY：基表投影，无 WHERE
    key_select = cte_selects[key_name]
    key_span = find_select_clause_span(key_select)
    if not key_span or _ods_has_top_level_clause(key_select, key_span, (r'\bWHERE\b', r'\bGROUP\s+BY\b')):
        return ''
    key_from = _ods_parse_from(key_select)
    if not key_from:
        return ''
    key_map = extract_select_expression_map_from_select(key_select)

    # _01_BASE：_MAIN INNER JOIN 基表（按身份列），无 WHERE/GROUP BY
    base_select = cte_selects[base_name]
    base_span = find_select_clause_span(base_select)
    if not base_span or _ods_has_top_level_clause(base_select, base_span, (r'\bWHERE\b', r'\bGROUP\s+BY\b')):
        return ''
    base_from = _ods_parse_from(base_select)
    if not base_from or base_from['table'].upper() != main_name.upper():
        return ''
    base_joins = _ods_parse_joins(base_select, base_span)
    if base_joins is None or len(base_joins) != 1 or base_joins[0]['type'] != 'INNER':
        return ''
    main_alias = base_from['alias']
    base_alias = base_joins[0]['alias']
    base_table = base_joins[0]['table']
    if base_alias.upper() == 'DX':
        return ''
    base_equalities = _ods_simple_equalities(base_joins[0]['conditions'], {main_alias, base_alias})
    if not base_equalities:
        return ''
    base_map = extract_select_expression_map_from_select(base_select)
    main_to_base = {}
    for left_alias, left_column, right_alias, right_column in base_equalities:
        if left_alias.upper() == main_alias.upper():
            main_to_base[left_column.upper()] = right_column
        else:
            main_to_base[right_column.upper()] = left_column

    # _99_FINAL：_01_BASE LEFT JOIN _02_DX（按身份列），无 WHERE/GROUP BY
    final_cte_select = cte_selects[final_name]
    final_span = find_select_clause_span(final_cte_select)
    if not final_span or _ods_has_top_level_clause(final_cte_select, final_span, (r'\bWHERE\b', r'\bGROUP\s+BY\b')):
        return ''
    final_from = _ods_parse_from(final_cte_select)
    if not final_from or final_from['table'].upper() != base_name.upper():
        return ''
    final_joins = _ods_parse_joins(final_cte_select, final_span)
    if (
        final_joins is None
        or len(final_joins) != 1
        or final_joins[0]['type'] != 'LEFT'
        or final_joins[0]['table'].upper() != dx_name.upper()
    ):
        return ''
    base_cte_alias = final_from['alias']
    dx_alias = final_joins[0]['alias']
    final_equalities = _ods_simple_equalities(final_joins[0]['conditions'], {base_cte_alias, dx_alias})
    if not final_equalities:
        return ''
    final_map = extract_select_expression_map_from_select(final_cte_select)
    for column in {item[0] for item in flag_conditions} | {del_column, time_column}:
        if column not in final_map:
            return ''

    # 身份列：_MAIN 输出 -> 基表字段（经 _00_KEY）
    main_to_source = {}
    for main_column, expression in branch_map.items():
        branch_match = re.match(rf'^\s*{re.escape(branch_key_alias)}\.([A-Za-z0-9_]+)\s*$', expression, re.IGNORECASE)
        if not branch_match:
            continue
        key_expression = key_map.get(branch_match.group(1).upper(), '')
        key_match = re.match(rf'^\s*{re.escape(key_from["alias"])}\.([A-Za-z0-9_]+)\s*$', key_expression, re.IGNORECASE)
        if not key_match:
            continue
        if key_from['table'].upper() != base_table.upper():
            return ''
        main_to_source[main_column] = key_match.group(1)
    if any(column not in main_to_source for column in main_to_base):
        return ''

    # _02_DX：_MAIN INNER JOIN 诊断表，聚合成 flag（GROUP BY 身份列）
    dx_select = cte_selects[dx_name]
    dx_span = find_select_clause_span(dx_select)
    if not dx_span:
        return ''
    dx_from = _ods_parse_from(dx_select)
    if not dx_from or dx_from['table'].upper() != main_name.upper():
        return ''
    dx_joins = _ods_parse_joins(dx_select, dx_span)
    if dx_joins is None or len(dx_joins) != 1 or dx_joins[0]['type'] != 'INNER':
        return ''
    dx_main_alias = dx_from['alias']
    diag_alias = dx_joins[0]['alias']
    diag_table = dx_joins[0]['table']
    diag_equalities = _ods_simple_equalities(dx_joins[0]['conditions'], {dx_main_alias, diag_alias})
    if not diag_equalities:
        return ''
    dx_map = extract_select_expression_map_from_select(dx_select)
    main_to_diag = {}
    for left_alias, left_column, right_alias, right_column in diag_equalities:
        if left_alias.upper() == dx_main_alias.upper():
            main_to_diag[left_column.upper()] = right_column
        else:
            main_to_diag[right_column.upper()] = left_column
    if any(column not in main_to_source for column in main_to_diag):
        return ''
    if set(main_to_diag) != set(main_to_base):
        return ''

    key_pairs = []
    for left_alias, left_column, right_alias, right_column in final_equalities:
        if left_alias.upper() == base_cte_alias.upper():
            key_column = left_column.upper()
            dx_key = right_column.upper()
        else:
            key_column = right_column.upper()
            dx_key = left_column.upper()
        base_expression = base_map.get(key_column, '')
        base_match = re.match(rf'^\s*{re.escape(main_alias)}\.([A-Za-z0-9_]+)\s*$', base_expression, re.IGNORECASE)
        if not base_match:
            return ''
        main_column = base_match.group(1).upper()
        if main_column not in main_to_base or dx_key not in dx_map:
            return ''
        key_pairs.append((dx_key, main_column))
    if set(main_to_base) != {main_column for _dx_key, main_column in key_pairs}:
        return ''

    # FINAL 里引用的 flag 必须由 _02_DX 聚合输出
    for column, _literal in flag_conditions:
        coalesce_match = re.match(
            r'^\s*COALESCE\s*\(\s*([A-Za-z0-9_]+)\.([A-Za-z0-9_]+)\s*,',
            final_map[column],
            re.IGNORECASE,
        )
        if coalesce_match:
            if coalesce_match.group(1).upper() != dx_alias.upper():
                return ''
            if coalesce_match.group(2).upper() not in dx_map:
                return ''

    # 重写 _02_DX：身份列用诊断表字段；其它 _MAIN 字段（如 birth_date）回连基表
    dx_rewritten = dx_select
    extra_main_columns = []
    masked_dx = mask_sql_string_literals(dx_select)
    for main_column in sorted({
        column.upper()
        for column in re.findall(_ods_qref(dx_main_alias) + r'([A-Za-z0-9_]+)', masked_dx, re.IGNORECASE)
    }):
        if main_column in main_to_diag:
            continue
        if main_column not in main_to_source:
            return ''
        extra_main_columns.append(main_column)
    for main_column, diag_column in main_to_diag.items():
        dx_rewritten = re.sub(
            _ods_qref(dx_main_alias) + re.escape(main_column) + r'\b',
            f'{diag_alias}.{diag_column}',
            dx_rewritten,
            flags=re.IGNORECASE,
        )
    for main_column in extra_main_columns:
        dx_rewritten = re.sub(
            _ods_qref(dx_main_alias) + re.escape(main_column) + r'\b',
            f'ie.{main_to_source[main_column]}',
            dx_rewritten,
            flags=re.IGNORECASE,
        )
    if re.search(_ods_qref(dx_main_alias), dx_rewritten, re.IGNORECASE):
        return ''
    dx_select_items = extract_select_clause(dx_rewritten)
    dx_where_conditions = extract_top_level_where_conditions_from_select(dx_rewritten)
    group_pos = find_top_level_keyword(dx_rewritten, 0, (r'\bGROUP\s+BY\b',))
    if group_pos == -1:
        return ''
    group_sql = dx_rewritten[group_pos:].strip().rstrip(';')
    allowed_qualifiers = {diag_alias.upper()}
    if extra_main_columns:
        allowed_qualifiers.add('IE')
    for chunk in (dx_select_items, *dx_where_conditions, group_sql):
        if _ods_qualifiers(chunk) - allowed_qualifiers:
            return ''

    dx_extra_join = ''
    if extra_main_columns:
        extra_conditions = [
            f'{diag_alias}.{diag_column} = ie.{main_to_source[main_column]}'
            for main_column, diag_column in main_to_diag.items()
        ]
        dx_extra_join = (
            f"\nINNER JOIN {base_table} ie\n  ON " + "\n AND ".join(extra_conditions)
        )

    # 组装：诊断标记 CTE + 基表 LEFT JOIN + 聚合
    new_metric_expression = simplify_redundant_expression_parentheses(
        _ods_expand_chain_expression(
            case_expression,
            final_map,
            base_map,
            main_to_source,
            final_alias,
            base_cte_alias,
            main_alias,
        )
    )
    for alias in (final_alias, base_cte_alias, main_alias):
        if re.search(_ods_qref(alias), new_metric_expression, re.IGNORECASE):
            return ''
    new_where_conditions = []
    for condition in outer_conditions:
        rewritten = simplify_redundant_expression_parentheses(
            _ods_expand_chain_expression(
                condition,
                final_map,
                base_map,
                main_to_source,
                final_alias,
                base_cte_alias,
                main_alias,
            )
        )
        for alias in (final_alias, base_cte_alias, main_alias):
            if re.search(_ods_qref(alias), rewritten, re.IGNORECASE):
                return ''
        new_where_conditions.append(rewritten)

    join_conditions = [
        f'{base_alias}.{main_to_base[main_column]} = {dx_alias}.{dx_key}'
        for dx_key, main_column in key_pairs
    ]
    dx_lines = dx_select_items.splitlines()
    dx_body = "SELECT\n" + "\n".join(["    " + dx_lines[0]] + dx_lines[1:])
    dx_body += f"\nFROM {diag_table} {diag_alias}" + dx_extra_join
    if dx_where_conditions:
        dx_body += "\nWHERE " + "\n  AND ".join(dx_where_conditions)
    dx_body += "\n" + group_sql

    prefix_end = re.search(r'(?im)^\s*WITH\b', sql_text)
    prefix = sql_text[:prefix_end.start()].rstrip() if prefix_end else ''
    optimized = (
        f"{prefix}\n"
        "-- SQL性能优化：旧 DataFactory 增量并集链路压缩为「诊断标记 + 基表半连接统计」\n\n"
        f"WITH {dx_name} AS (\n{dx_body}\n)\n"
        f"SELECT SUM({new_metric_expression}) AS ODS_VALUE\n"
        f"FROM {base_table} {base_alias}\n"
        f"LEFT JOIN {dx_name} {dx_alias}\n"
        f"  ON " + "\n AND ".join(join_conditions) + "\n"
        f"WHERE " + "\n  AND ".join(new_where_conditions) + ";\n"
    )
    try:
        validate_generated_sql_syntax_quality(optimized, 'ODS')
    except ValueError:
        return ''
    print("  ✅ ODS 旧 DF 增量并集链路已压缩为「诊断标记 + 基表半连接统计」")
    return optimized


def _ods_find_suffix_cte(cte_selects, suffix):
    for name in reversed(list(cte_selects)):
        if name.upper().endswith(suffix):
            return name
    return ''


def _ods_normalize_join_condition(condition):
    return re.sub(r'\s+', ' ', condition or '').strip().lower()


def collapse_union_main_with_base_consumer(layer_name, sql_text):
    """折叠旧 DF 增量并集主表：当 _01_BASE 用同样的身份列回连基表时成立。

    与通用折叠的区别：这里首段是 `_00_KEY INNER JOIN 基表`（不是纯 LEFT JOIN），
    但下游 `_01_BASE` 会按完全相同的身份列再次 INNER JOIN 基表，因此
    `_01_BASE(_MAIN)` 与 `_01_BASE(首段)` 行集相同，其余增量分支不影响最终行集。
    无法证明时返回空串。
    """
    if normalize_sql_identifier(layer_name) != 'ODS' or not sql_text:
        return ''
    cte_selects, final_select = extract_top_level_cte_selects(sql_text)
    if not cte_selects or not final_select:
        return ''
    main_name = _ods_find_suffix_cte(cte_selects, '_MAIN')
    base_name = _ods_find_suffix_cte(cte_selects, '_01_BASE')
    final_name = _ods_find_suffix_cte(cte_selects, '_99_FINAL')
    key_name = _ods_find_suffix_cte(cte_selects, '_00_KEY')
    if not all((main_name, base_name, final_name, key_name)):
        return ''

    outer_from = _ods_parse_from(final_select)
    if not outer_from or outer_from['table'].upper() != final_name.upper():
        return ''
    final_from = _ods_parse_from(cte_selects[final_name])
    if not final_from or final_from['table'].upper() != base_name.upper():
        return ''

    base_select = cte_selects[base_name]
    base_span = find_select_clause_span(base_select)
    if not base_span or _ods_has_top_level_clause(base_select, base_span, (r'\bWHERE\b', r'\bGROUP\s+BY\b')):
        return ''
    base_from = _ods_parse_from(base_select)
    if not base_from or base_from['table'].upper() != main_name.upper():
        return ''
    base_joins = _ods_parse_joins(base_select, base_span)
    if base_joins is None or len(base_joins) != 1 or base_joins[0]['type'] != 'INNER':
        return ''
    base_table = base_joins[0]['table']
    main_alias = base_from['alias']
    base_alias = base_joins[0]['alias']
    base_equalities = _ods_simple_equalities(base_joins[0]['conditions'], {main_alias, base_alias})
    if not base_equalities:
        return ''
    main_to_base = {}
    for left_alias, left_column, right_alias, right_column in base_equalities:
        if left_alias.upper() == main_alias.upper():
            main_to_base[left_column.upper()] = right_column
        else:
            main_to_base[right_column.upper()] = left_column

    key_select = cte_selects[key_name]
    key_span = find_select_clause_span(key_select)
    if not key_span or _ods_has_top_level_clause(key_select, key_span, (r'\bWHERE\b', r'\bGROUP\s+BY\b')):
        return ''
    key_from = _ods_parse_from(key_select)
    if not key_from or key_from['table'].upper() != base_table.upper():
        return ''

    main_select = cte_selects[main_name]
    main_span = find_select_clause_span(main_select)
    if not main_span or _ods_has_top_level_clause(main_select, main_span, (r'\bWHERE\b', r'\bGROUP\s+BY\b')):
        return ''
    operators, branches = split_top_level_union_branches(main_select)
    if len(branches) < 2 or any(operator != 'UNION' for operator in operators):
        return ''
    if len({union_branch_projection_signature(branch) for branch in branches}) != 1:
        return ''
    if any(union_branch_first_source(branch).upper() != key_name.upper() for branch in branches):
        return ''
    first_branch = branches[0]
    first_span = find_select_clause_span(first_branch)
    if not first_span or _ods_has_top_level_clause(first_branch, first_span, (r'\bWHERE\b', r'\bGROUP\s+BY\b')):
        return ''
    first_from = _ods_parse_from(first_branch)
    if not first_from or first_from['table'].upper() != key_name.upper():
        return ''
    first_joins = _ods_parse_joins(first_branch, first_span)
    if (
        first_joins is None
        or len(first_joins) != 1
        or first_joins[0]['type'] != 'INNER'
        or first_joins[0]['table'].upper() != base_table.upper()
    ):
        return ''
    first_equalities = _ods_simple_equalities(
        first_joins[0]['conditions'],
        {first_from['alias'], first_joins[0]['alias']},
    )
    if not first_equalities:
        return ''
    first_key_map = {}
    for left_alias, left_column, right_alias, right_column in first_equalities:
        if left_alias.upper() == first_from['alias'].upper():
            first_key_map[left_column.upper()] = right_column
        else:
            first_key_map[right_column.upper()] = left_column
    if first_key_map != main_to_base:
        return ''

    branch_map = extract_select_expression_map_from_select(first_branch)
    for main_column in main_to_base:
        expression = branch_map.get(main_column, '')
        if not re.match(
            rf'^\s*{re.escape(first_from["alias"])}\.[A-Za-z0-9_]+\s*$',
            expression,
            re.IGNORECASE,
        ):
            return ''

    spans = collect_top_level_cte_spans(sql_text)
    main_span_info = next((span for span in spans if span[0] == main_name), None)
    if main_span_info is None:
        return ''
    _name, open_index, close_index = main_span_info
    optimized = sql_text[:open_index + 1] + "\n" + first_branch + "\n" + sql_text[close_index:]

    prefix_end = re.search(r'(?im)^\s*WITH\b', optimized)
    if prefix_end:
        note = "-- SQL性能优化：旧 DF 增量并集主表折叠为基表回连（保留其余链路）\n"
        optimized = optimized[:prefix_end.start()] + note + optimized[prefix_end.start():]
    try:
        validate_generated_sql_syntax_quality(optimized, 'ODS')
    except ValueError:
        return ''
    print("  ✅ ODS 主表 CTE 已折叠为基表回连（首段与下游回连同键）")
    return optimized


_ODS_PRUNE_RESERVED = {
    'ON', 'WHERE', 'GROUP', 'ORDER', 'LEFT', 'RIGHT', 'INNER', 'FULL', 'JOIN',
    'UNION', 'HAVING', 'LIMIT', 'AS', 'SELECT', 'FROM',
}
_ODS_PRUNE_REF = re.compile(r'(?<![A-Za-z0-9_.])([A-Za-z0-9_]+)\.([A-Za-z0-9_]+)')
_ODS_PRUNE_EQ = re.compile(r'^\s*([A-Za-z0-9_]+)\.([A-Za-z0-9_]+)\s*=\s*([A-Za-z0-9_]+)\.([A-Za-z0-9_]+)\s*$')


class _OdsPruneError(Exception):
    pass


def _ods_prune_refs(text):
    return {
        (alias.upper(), column.upper())
        for alias, column in _ODS_PRUNE_REF.findall(mask_sql_string_literals(text or ''))
    }


def _ods_prune_from(select_sql):
    span = find_select_clause_span(select_sql)
    if not span:
        return None, None
    position = find_top_level_keyword(select_sql, span[1], (r'\bFROM\b',))
    if position == -1:
        return None, span
    match = re.match(
        r'\s*FROM\s+([A-Za-z0-9_@$.]+)(?:\s+(?:AS\s+)?([A-Za-z0-9_]+))?',
        select_sql[position:],
        re.IGNORECASE,
    )
    if not match:
        return None, span
    table = match.group(1)
    alias = match.group(2) or table.split('.')[-1]
    if alias.upper() in _ODS_PRUNE_RESERVED:
        alias = table.split('.')[-1]
    return {'table': table, 'alias': alias, 'position': position}, span


def _ods_prune_joins(select_sql, span):
    result = []
    for start, end in iter_top_level_join_spans(select_sql, span[1]):
        join_sql = select_sql[start:end]
        match = re.match(
            r'\s*(?:(LEFT|RIGHT|INNER|FULL)\s+)?JOIN\s+([A-Za-z0-9_@$.]+)'
            r'(?:\s+(?:AS\s+)?([A-Za-z0-9_]+))?',
            join_sql,
            re.IGNORECASE,
        )
        if not match:
            raise _OdsPruneError('join parse')
        table = match.group(2)
        alias = match.group(3) or table.split('.')[-1]
        if alias.upper() in _ODS_PRUNE_RESERVED:
            alias = table.split('.')[-1]
        on_position = find_top_level_keyword(join_sql, 0, (r'\bON\b',))
        conditions = split_top_level_and_conditions(join_sql[on_position + len('ON'):]) if on_position != -1 else []
        result.append({
            'type': (match.group(1) or 'INNER').upper(),
            'table': table,
            'alias': alias,
            'conditions': conditions,
            'sql': join_sql,
            'start': start,
            'end': end,
        })
    return result


def _ods_prune_cte_name(nodes, table):
    if not table:
        return ''
    normalized = table.upper()
    base = normalized.split('.')[-1]
    for name in nodes:
        if name.upper() == normalized or name.upper() == base:
            return name
    return ''


def _ods_prune_where(body):
    return extract_top_level_where_conditions_from_select(body)


def _ods_prune_group_text(body):
    span = find_select_clause_span(body)
    position = find_top_level_keyword(body, span[1], (r'\bGROUP\s+BY\b',))
    return body[position:].strip() if position != -1 else ''


def _ods_prune_group_columns(node):
    text = _ods_prune_group_text(node['body'])
    if not text:
        return set()
    columns = set()
    for item in split_sql_csv(text[len('GROUP BY'):]):
        match = re.match(r'^\s*([A-Za-z0-9_]+)\.([A-Za-z0-9_]+)\s*$', item.strip())
        if not match:
            return None
        columns.add(match.group(2).upper())
    return columns


def _ods_prune_child_keys(join):
    keys = set()
    for condition in join['conditions']:
        match = _ODS_PRUNE_EQ.match(condition)
        if not match:
            return None
        left_alias, left_column, right_alias, right_column = match.groups()
        if left_alias.upper() == join['alias'].upper():
            keys.add(left_column.upper())
        elif right_alias.upper() == join['alias'].upper():
            keys.add(right_column.upper())
        else:
            return None
    return keys


def _ods_prune_join_droppable(nodes, join):
    if join['type'] != 'LEFT':
        return False
    child_name = _ods_prune_cte_name(nodes, join['table'])
    if not child_name:
        return False
    child = nodes[child_name]
    if child['derived'] or 'DISTINCT' in child['modifier'].upper():
        return False
    group_columns = _ods_prune_group_columns(child)
    keys = _ods_prune_child_keys(join)
    return bool(group_columns and keys and group_columns == keys)


def _ods_prune_parse(sql_text):
    cte_selects, final_select = extract_top_level_cte_selects(sql_text)
    if not cte_selects or not final_select:
        raise _OdsPruneError('no cte')
    nodes = {}
    for name, body in cte_selects.items():
        span = find_select_clause_span(body)
        if not span:
            raise _OdsPruneError('no span')
        modifier, items_sql = split_select_modifier_prefix(extract_select_clause(body))
        items = []
        for raw in split_sql_csv(items_sql):
            expression, alias = split_expression_alias(raw)
            alias = (alias or infer_simple_select_output_field(expression) or '').upper()
            if not alias:
                raise _OdsPruneError(f'missing alias {name}')
            items.append({'expr': expression.strip(), 'alias': alias, 'raw': raw.strip()})
        if len({item['alias'] for item in items}) != len(items):
            raise _OdsPruneError(f'duplicate alias {name}')
        table, _ = _ods_prune_from(body)
        derived = None
        if table:
            joins = _ods_prune_joins(body, span)
            aliases = {table['alias'].upper(): table['table'].upper()}
            for join in joins:
                aliases[join['alias'].upper()] = join['table'].upper()
            from_end = joins[0]['start'] if joins else len(body)
        else:
            position = find_top_level_keyword(body, span[1], (r'\bFROM\b',))
            open_position = skip_sql_gap(body, position + len('FROM'))
            if open_position >= len(body) or body[open_position] != '(':
                raise _OdsPruneError(f'no derived {name}')
            close_position = find_matching_parenthesis(body, open_position)
            if close_position == -1:
                raise _OdsPruneError('derived close')
            inner = body[open_position + 1:close_position]
            alias_match = re.match(r'\s*(?:AS\s+)?([A-Za-z0-9_]+)', body[close_position + 1:])
            if not alias_match:
                raise _OdsPruneError('derived alias')
            inner_span = find_select_clause_span(inner)
            inner_table, _ = _ods_prune_from(inner)
            if not inner_table:
                raise _OdsPruneError('inner table')
            inner_joins = _ods_prune_joins(inner, inner_span)
            inner_aliases = {inner_table['alias'].upper(): inner_table['table'].upper()}
            for join in inner_joins:
                inner_aliases[join['alias'].upper()] = join['table'].upper()
            inner_modifier, inner_sql = split_select_modifier_prefix(extract_select_clause(inner))
            inner_items = []
            for raw in split_sql_csv(inner_sql):
                expression, raw_alias = split_expression_alias(raw)
                raw_alias = (raw_alias or infer_simple_select_output_field(expression) or '').upper()
                if not raw_alias:
                    raise _OdsPruneError('inner alias')
                inner_items.append({'expr': expression.strip(), 'alias': raw_alias, 'raw': raw.strip()})
            derived = {
                'inner': inner,
                'alias': alias_match.group(1).upper(),
                'open': open_position,
                'close': close_position,
                'table': inner_table,
                'aliases': inner_aliases,
                'joins': inner_joins,
                'modifier': inner_modifier,
                'items': inner_items,
                'map': {item['alias']: item for item in inner_items},
            }
            joins = []
            aliases = {}
            from_end = 0
        nodes[name] = {
            'name': name,
            'body': body,
            'span': span,
            'modifier': modifier,
            'items': items,
            'map': {item['alias']: item for item in items},
            'table': table,
            'joins': joins,
            'aliases': aliases,
            'derived': derived,
            'from_end': from_end,
            'kept_joins': [],
        }
    return nodes, final_select


def _ods_prune_require(required, name, columns):
    if name not in required:
        raise _OdsPruneError(f'unknown {name}')
    before = len(required[name])
    required[name].update(columns)
    return len(required[name]) != before


def _ods_prune_derived(node, required, inner_required, nodes):
    derived = node['derived']
    outer_required = required[node['name']]
    if not outer_required:
        return False
    needed = set()
    outer_items = node['items'] if 'DISTINCT' in node['modifier'].upper() else [node['map'][column] for column in outer_required]
    for item in outer_items:
        for _alias, column in _ods_prune_refs(item['expr']):
            needed.add(column)
    for condition in _ods_prune_where(node['body']):
        for _alias, column in _ods_prune_refs(condition):
            needed.add(column)
    for item in derived['items']:
        if item['alias'] in needed and 'OVER' in item['expr'].upper():
            for _alias, column in _ods_prune_refs(item['expr']):
                needed.add(column)
    changed = _ods_prune_require(inner_required, node['name'], needed)
    for item in derived['items']:
        if item['alias'] in needed:
            for alias, column in _ods_prune_refs(item['expr']):
                child = derived['aliases'].get(alias)
                child_name = _ods_prune_cte_name(nodes, child) if child else ''
                if child_name:
                    changed |= _ods_prune_require(required, child_name, {column})
    return changed


def _ods_prune_process(node, required, inner_required, nodes):
    if node['derived']:
        return _ods_prune_derived(node, required, inner_required, nodes)
    texts = []
    if 'DISTINCT' in node['modifier'].upper():
        texts.extend(item['expr'] for item in node['items'])
    else:
        for column in required[node['name']]:
            item = node['map'].get(column)
            if not item:
                raise _OdsPruneError(f'missing {node["name"]}.{column}')
            texts.append(item['expr'])
    texts.extend(_ods_prune_where(node['body']))
    texts.append(_ods_prune_group_text(node['body']))
    used_aliases = {alias for alias, _column in _ods_prune_refs(' '.join(texts))}
    kept = []
    dropped = set()
    changed = True
    while changed:
        changed = False
        for join in node['joins']:
            if join in kept or id(join) in dropped:
                continue
            if join['alias'].upper() in used_aliases:
                kept.append(join)
                used_aliases |= {alias for alias, _column in _ods_prune_refs(' '.join(join['conditions']))}
                changed = True
            elif _ods_prune_join_droppable(nodes, join):
                dropped.add(id(join))
                changed = True
            else:
                kept.append(join)
                used_aliases |= {alias for alias, _column in _ods_prune_refs(' '.join(join['conditions']))}
                changed = True
    available = {node['table']['alias'].upper()} | {join['alias'].upper() for join in kept}
    changed = True
    while changed:
        changed = False
        for join in list(kept):
            condition_aliases = {alias for alias, _column in _ods_prune_refs(' '.join(join['conditions']))}
            if (condition_aliases - available) - {join['alias'].upper()}:
                kept.remove(join)
                changed = True
                available = {node['table']['alias'].upper()} | {join['alias'].upper() for join in kept}
    node['kept_joins'] = kept
    texts.extend(' '.join(join['conditions']) for join in kept)
    changed = False
    for alias, column in _ods_prune_refs(' '.join(texts)):
        child = node['aliases'].get(alias)
        child_name = _ods_prune_cte_name(nodes, child) if child else ''
        if child_name:
            changed |= _ods_prune_require(required, child_name, {column})
    return changed


def _ods_prune_required(nodes, final_select):
    required = {name: set() for name in nodes}
    inner_required = {name: set() for name in nodes}
    final_text = ' '.join(extract_select_expression_map_from_select(final_select).values())
    final_text += ' ' + ' '.join(_ods_prune_where(final_select))
    final_table, _ = _ods_prune_from(final_select)
    for alias, column in _ods_prune_refs(final_text):
        if final_table and final_table['alias'].upper() == alias:
            child_name = _ods_prune_cte_name(nodes, final_table['table'])
            if child_name:
                required[child_name].add(column)
    for _ in range(30):
        changed = False
        for node in nodes.values():
            changed |= _ods_prune_process(node, required, inner_required, nodes)
        if not changed:
            break
    else:
        raise _OdsPruneError('not stable')
    return required, inner_required


def _ods_prune_closure(nodes, final_select):
    final_table, _ = _ods_prune_from(final_select)
    start = []
    if final_table:
        name = _ods_prune_cte_name(nodes, final_table['table'])
        if name:
            start.append(name)
    seen = set()
    stack = list(start)
    while stack:
        name = stack.pop()
        if name in seen:
            continue
        seen.add(name)
        node = nodes[name]
        if node['derived']:
            child = _ods_prune_cte_name(nodes, node['derived']['table']['table'])
            if child:
                stack.append(child)
        else:
            child = _ods_prune_cte_name(nodes, node['table']['table'])
            if child:
                stack.append(child)
        for join in node['kept_joins']:
            child = _ods_prune_cte_name(nodes, join['table'])
            if child:
                stack.append(child)
    return seen


def _ods_prune_rebuild(nodes, required, inner_required, closure, final_select):
    bodies = {}
    for name in nodes:
        if name not in closure:
            continue
        node = nodes[name]
        if node['derived']:
            derived = node['derived']
            outer_keep = node['items'] if 'DISTINCT' in node['modifier'].upper() else [
                item for item in node['items'] if item['alias'] in required[name]
            ]
            inner_keep = [item for item in derived['items'] if item['alias'] in inner_required[name]]
            if not outer_keep or not inner_keep:
                raise _OdsPruneError('empty derived')
            inner_body = (
                "SELECT" + (" " + derived['modifier'] if derived['modifier'] else "") + "\n"
                + ",\n".join("        " + item['raw'] for item in inner_keep)
                + "\n" + select_clause_tail(derived['inner'])
            )
            middle = node['body'][node['span'][1]:derived['open'] + 1]
            tail = node['body'][derived['close']:]
            bodies[name] = (
                "SELECT" + (" " + node['modifier'] if node['modifier'] else "") + "\n"
                + ",\n".join("    " + item['raw'] for item in outer_keep)
                + "\n" + middle + "\n" + inner_body + "\n" + tail
            )
        else:
            keep = node['items'] if 'DISTINCT' in node['modifier'].upper() else [
                item for item in node['items'] if item['alias'] in required[name]
            ]
            if not keep:
                raise _OdsPruneError(f'empty {name}')
            from_sql = node['body'][node['span'][1]:node['from_end']]
            after = node['body'][node['joins'][-1]['end']:] if node['joins'] else ''
            join_sql = ''.join(join['sql'] for join in node['kept_joins'])
            bodies[name] = (
                "SELECT" + (" " + node['modifier'] if node['modifier'] else "") + "\n"
                + ",\n".join("    " + item['raw'] for item in keep)
                + "\n" + from_sql + join_sql + after
            )
    if not bodies:
        raise _OdsPruneError('empty bodies')
    parts = [f"{name} AS (\n{bodies[name]}\n)" for name in nodes if name in bodies]
    return "WITH " + ",\n".join(parts) + "\n" + final_select.rstrip().rstrip(';') + ";"


def _ods_prune_collapse_main(sql_text):
    cte_selects, _final = extract_top_level_cte_selects(sql_text)
    main_name = next((name for name in cte_selects if name.upper().endswith('_MAIN')), '')
    if not main_name:
        return sql_text
    body = cte_selects[main_name]
    match = re.search(r'(?is)^\s*SELECT\s+DISTINCT\b.*?\bFROM\s*\(', body)
    if not match:
        return sql_text
    open_position = body.find('(', match.start())
    close_position = find_matching_parenthesis(body, open_position)
    if close_position == -1:
        return sql_text
    inner = body[open_position + 1:close_position]
    operators, branches = split_top_level_union_branches(inner)
    if len(branches) < 2 or any(operator != 'UNION ALL' for operator in operators):
        return sql_text
    if len({union_branch_projection_signature(branch) for branch in branches}) != 1:
        return sql_text
    first_source = union_branch_first_source(branches[0])
    if any(union_branch_first_source(branch) != first_source for branch in branches[1:]):
        return sql_text
    first = branches[0]
    span = find_select_clause_span(first)
    if not span or find_top_level_keyword(first, span[1], (r'\bWHERE\b', r'\bGROUP\s+BY\b', r'\bHAVING\b')) != -1:
        return sql_text
    for start, end in iter_top_level_join_spans(first, span[1]):
        if not re.match(r'(?i)^\s*LEFT\s+(?:OUTER\s+)?JOIN\b', first[start:end].lstrip()):
            return sql_text
    new_body = body[:open_position + 1] + "\n" + first + "\n" + body[close_position:]
    info = next((span for span in collect_top_level_cte_spans(sql_text) if span[0] == main_name), None)
    if info is None:
        return sql_text
    _name, start, end = info
    return sql_text[:start + 1] + new_body + sql_text[end:]


def prune_neu_ods_cte_dependencies(layer_name, sql_text):
    """NEU 质控链路：按指标依赖裁剪未使用的 CTE/列，并折叠冗余 UNION ALL 主表。

    只处理 `TMP_NEU_QCTAG_*` 这一族固定形态；其他链路原样返回。裁剪只删除：
    - 下游未引用的 select 项；
    - 下游未引用、且被 JOIN 的 CTE 在键上唯一（GROUP BY 恰好等于 JOIN 键）的 LEFT JOIN；
    - 因此不再被引用的 CTE。
    DISTINCT CTE 的投影保持不动，避免改变去重粒度；最终 SELECT/WHERE 不改。
    """
    if normalize_sql_identifier(layer_name) != 'ODS' or not sql_text:
        return ''
    cte_selects, final_select = extract_top_level_cte_selects(sql_text)
    if len(cte_selects) < 8 or 'TARGET_ROWS' not in cte_selects:
        return ''
    names = [name for name in cte_selects if name != 'TARGET_ROWS']
    if not names or any(not name.upper().startswith('TMP_NEU_QCTAG_') for name in names):
        return ''
    if not any(name.upper().endswith('_MAIN') for name in names):
        return ''
    if not any(name.upper().endswith('_99_FINAL') for name in names):
        return ''

    collapsed = _ods_prune_collapse_main(sql_text)
    try:
        nodes, final_select = _ods_prune_parse(collapsed)
        main_name = next((name for name in nodes if name.upper().endswith('_MAIN')), '')
        if not main_name:
            return ''
        if re.search(r'\bUNION\b', mask_sql_string_literals(nodes[main_name]['body']), re.IGNORECASE):
            return ''
        # 只允许 MAIN/TARGET_ROWS 含派生 SELECT；其余 CTE 必须是单层 SELECT，避免子查询误裁剪。
        for name, node in nodes.items():
            masked = mask_sql_string_literals(node['body'])
            select_count = len(re.findall(r'\bSELECT\b', masked, re.IGNORECASE))
            if name.upper().endswith('_MAIN') or name == 'TARGET_ROWS':
                if select_count > 2:
                    return ''
            elif select_count != 1:
                return ''
        required, inner_required = _ods_prune_required(nodes, final_select)
        closure = _ods_prune_closure(nodes, final_select)
        optimized = _ods_prune_rebuild(nodes, required, inner_required, closure, final_select)
        prefix_match = re.search(r'(?im)^\s*WITH\b', collapsed)
        prefix = collapsed[:prefix_match.start()] if prefix_match else ''
        optimized = (
            prefix
            + "-- SQL性能优化：按指标依赖裁剪未使用的 CTE/列，并折叠冗余 UNION ALL 主表\n\n"
            + optimized
        )
        if optimized.count('(') != optimized.count(')'):
            return ''
        if len(optimized.splitlines()) >= len(sql_text.splitlines()) * 0.85:
            return ''
        try:
            validate_generated_sql_syntax_quality(optimized, 'ODS')
        except ValueError:
            return ''
    except _OdsPruneError:
        return ''
    except Exception:
        return ''
    print("  ✅ ODS 已按指标依赖裁剪 CTE/列并折叠冗余 UNION ALL 主表")
    return optimized


def is_pure_row_count_metric_expression(expression):
    """识别不依赖字段值的行数统计表达式。"""
    text = strip_balanced_outer_parentheses((expression or '').strip())
    normalized = re.sub(r'\s+', ' ', text).strip().upper()
    if re.fullmatch(r'COUNT\s*\(\s*(?:\*|1)\s*\)', normalized, re.IGNORECASE):
        return True
    return bool(re.fullmatch(
        r'SUM\s*\(\s*CASE\s+WHEN\s+1\s*=\s*1\s+THEN\s+1\s+ELSE\s+0\s+END\s*\)',
        normalized,
        re.IGNORECASE,
    ))


def is_direct_count_metric_expression(expression):
    """识别原始 COUNT 行数统计；用于需要重新选择底层过滤来源的窄 fallback。"""
    text = strip_balanced_outer_parentheses((expression or '').strip())
    normalized = re.sub(r'\s+', ' ', text).strip().upper()
    return bool(re.fullmatch(r'COUNT\s*\(\s*(?:\*|1)\s*\)', normalized, re.IGNORECASE))


def extract_top_level_derived_from_select_span(select_sql):
    """提取顶层 FROM 派生表 SELECT、别名和括号位置。"""
    select_sql = strip_sql_statement_semicolon(select_sql or '')
    span = find_select_clause_span(select_sql)
    if not span:
        return '', '', -1, -1
    from_start = find_top_level_keyword(select_sql, span[1], (r'\bFROM\b',))
    if from_start == -1:
        return '', '', -1, -1
    rest_start = skip_sql_gap(select_sql, from_start + len('FROM'))
    if rest_start >= len(select_sql) or select_sql[rest_start] != '(':
        return '', '', -1, -1
    rest_end = find_matching_parenthesis(select_sql, rest_start)
    if rest_end == -1:
        return '', '', -1, -1
    alias_match = re.match(
        r'\s*(?:AS\s+)?([A-Z_][A-Z0-9_]*)\b',
        select_sql[rest_end + 1:],
        re.IGNORECASE,
    )
    if not alias_match:
        return '', '', -1, -1
    return select_sql[rest_start + 1:rest_end].strip(), alias_match.group(1).upper(), rest_start, rest_end


def extract_top_level_derived_from_select(select_sql):
    """提取顶层 FROM 派生表 SELECT 和别名。"""
    inner_select, alias, _start, _end = extract_top_level_derived_from_select_span(select_sql)
    return inner_select, alias


def derived_alias_required_fields_outside_inner_select(select_sql, derived_alias, inner_start, inner_end):
    """提取外层查询中实际引用的派生表输出字段。"""
    derived_alias = normalize_sql_identifier(derived_alias)
    if not select_sql or not derived_alias or inner_start < 0 or inner_end < inner_start:
        return []
    outer_sql = f"{select_sql[:inner_start]} {select_sql[inner_end + 1:]}"
    return ordered_unique_upper(re.findall(
        rf'\b{re.escape(derived_alias)}\.([A-Z_][A-Z0-9_]*)\b',
        outer_sql,
        re.IGNORECASE,
    ))


def collect_top_level_derived_source_spans(select_sql):
    """收集当前 SELECT 顶层 FROM/JOIN 派生表的括号范围、别名和内部 SELECT。"""
    select_sql = strip_sql_statement_semicolon(select_sql or '')
    span = find_select_clause_span(select_sql)
    if not span:
        return []

    result = []
    inner_select, alias, open_index, close_index = extract_top_level_derived_from_select_span(select_sql)
    if inner_select and alias and open_index >= 0 and close_index > open_index:
        result.append({
            'alias': alias.upper(),
            'open_index': open_index,
            'close_index': close_index,
            'select_sql': inner_select,
        })

    for join_start, join_end in iter_top_level_join_spans(select_sql, span[1]):
        join_sql = select_sql[join_start:join_end]
        parsed = parse_top_level_derived_join(join_sql)
        if not parsed:
            continue
        join_match = re.match(
            r'\s*((?:LEFT|RIGHT|INNER|FULL)\s+JOIN|JOIN)\s+',
            join_sql,
            re.IGNORECASE,
        )
        if not join_match:
            continue
        relative_open = skip_sql_gap(join_sql, join_match.end())
        if relative_open >= len(join_sql) or join_sql[relative_open] != '(':
            continue
        relative_close = find_matching_parenthesis(join_sql, relative_open)
        if relative_close == -1:
            continue
        result.append({
            'alias': parsed['alias'].upper(),
            'open_index': join_start + relative_open,
            'close_index': join_start + relative_close,
            'select_sql': join_sql[relative_open + 1:relative_close].strip(),
        })
    return sorted(result, key=lambda item: item['open_index'])


def select_projects_star(select_sql):
    """判断 SELECT 是否通过 `*` 隐式投影派生表字段。"""
    select_clause = extract_select_clause(select_sql)
    if not select_clause:
        return False
    _modifier, select_items_sql = split_select_modifier_prefix(select_clause)
    return any(
        re.fullmatch(r'(?:[A-Z_][A-Z0-9_]*\.)?\*', split_expression_alias(item)[0].strip(), re.IGNORECASE)
        for item in split_sql_csv(select_items_sql)
    )


def append_provable_missing_select_output_aliases(select_sql, required_fields):
    """为可由同名来源字段唯一证明的复杂 SELECT 表达式补输出别名。"""
    required_fields = ordered_unique_upper(required_fields or [])
    if not select_sql or not required_fields or select_projects_star(select_sql):
        return select_sql

    expression_map = extract_select_expression_map_from_select(select_sql)
    missing_fields = missing_projection_fields(expression_map, required_fields)
    if not missing_fields:
        return select_sql

    span = find_select_clause_span(select_sql)
    if not span:
        return select_sql
    modifier, select_items_sql = split_select_modifier_prefix(select_sql[span[0]:span[1]].strip())
    items = split_sql_csv(select_items_sql)
    candidates_by_field = {field: [] for field in missing_fields}
    item_matching_fields = {}
    for index, item in enumerate(items):
        expression, alias = split_expression_alias(item)
        if alias or infer_simple_select_output_field(expression):
            continue
        referenced_fields = set(re.findall(
            r'\b[A-Z_][A-Z0-9_]*\.([A-Z_][A-Z0-9_]*)\b',
            mask_sql_string_literals(expression),
            re.IGNORECASE,
        ))
        if len({value.upper() for value in referenced_fields}) != 1:
            continue
        matching_fields = [field for field in missing_fields if field.upper() in {value.upper() for value in referenced_fields}]
        if matching_fields:
            item_matching_fields[index] = matching_fields
            for field in matching_fields:
                candidates_by_field[field].append(index)

    repaired_items = list(items)
    claimed_indexes = set()
    claimed_fields = set()
    for field in missing_fields:
        candidate_indexes = candidates_by_field.get(field) or []
        if len(candidate_indexes) != 1:
            continue
        index = candidate_indexes[0]
        if index in claimed_indexes or len(item_matching_fields.get(index, [])) != 1:
            continue
        repaired_items[index] = f"{items[index].rstrip()} AS {field}"
        claimed_indexes.add(index)
        claimed_fields.add(field.upper())

    # 外层引用字段可能没有出现在内层 SELECT，却已经在当前内层作用域的
    # WHERE/JOIN/窗口表达式中以 `别名.同名字段` 出现。此时字段来源可由
    # 当前顶层可见别名唯一证明，可以把它补入派生表输出；若同名字段来自
    # 多个来源，仍保持失败，禁止按字段名猜测。
    remaining_fields = [field for field in missing_fields if field.upper() not in claimed_fields]
    top_alias_to_table, _top_table_to_alias = extract_top_level_table_alias_map(select_sql)
    visible_aliases = ordered_unique_upper(top_alias_to_table.keys())
    non_select_scope = mask_sql_string_literals(select_clause_tail(select_sql))
    appended_items = []
    for field in remaining_fields:
        candidates = [
            alias
            for alias in visible_aliases
            if re.search(
                rf'\b{re.escape(alias)}\s*\.\s*{re.escape(field)}\b',
                non_select_scope,
                re.IGNORECASE,
            )
        ]
        candidates = ordered_unique_upper(candidates)
        if len(candidates) == 1:
            appended_items.append(f"{candidates[0]}.{field} AS {field}")

    if not claimed_indexes and not appended_items:
        return select_sql
    repaired_items.extend(appended_items)
    first_item = repaired_items[0]
    if modifier:
        first_item = f"{modifier} {first_item}"
    rendered_clause = "\n    " + ",\n    ".join([first_item, *repaired_items[1:]]) + "\n"
    return f"{select_sql[:span[0]]}{rendered_clause}{select_sql[span[1]:]}"


def repair_missing_derived_select_output_aliases(select_sql):
    """递归修复派生表外层引用、内层复杂表达式缺少同名输出别名的问题。"""
    select_sql = strip_sql_statement_semicolon(select_sql or '')
    if not select_sql:
        return select_sql
    derived_sources = collect_top_level_derived_source_spans(select_sql)
    if not derived_sources:
        return select_sql

    outer_scope = select_sql
    for source in reversed(derived_sources):
        outer_scope = (
            f"{outer_scope[:source['open_index'] + 1]} "
            f"{outer_scope[source['close_index']:]}"
        )

    replacements = []
    for source in derived_sources:
        required_fields = extract_required_fields_for_derived_alias(outer_scope, source['alias'])
        repaired_inner = repair_missing_derived_select_output_aliases(source['select_sql'])
        repaired_inner = append_provable_missing_select_output_aliases(repaired_inner, required_fields)
        replacements.append((source['open_index'], source['close_index'], repaired_inner))

    result = select_sql
    for open_index, close_index, repaired_inner in reversed(replacements):
        result = f"{result[:open_index + 1]}\n{repaired_inner}\n{result[close_index:]}"
    return result


def validate_derived_select_output_references(select_sql, layer='SQL'):
    """校验派生表外层引用的字段确实由内部 SELECT 输出。"""
    select_sql = strip_sql_statement_semicolon(select_sql or '')
    if not select_sql:
        return
    derived_sources = collect_top_level_derived_source_spans(select_sql)
    if not derived_sources:
        return

    outer_scope = select_sql
    for source in reversed(derived_sources):
        outer_scope = (
            f"{outer_scope[:source['open_index'] + 1]} "
            f"{outer_scope[source['close_index']:]}"
        )
    for source in derived_sources:
        inner_select = source['select_sql']
        validate_derived_select_output_references(inner_select, layer)
        if select_projects_star(inner_select):
            continue
        required_fields = extract_required_fields_for_derived_alias(outer_scope, source['alias'])
        missing_fields = missing_projection_fields(
            extract_select_expression_map_from_select(inner_select),
            required_fields,
        )
        if missing_fields:
            raise ValueError(
                f"{layer} SQL 静态校验失败：派生表 {source['alias']} 未输出外层引用字段 "
                f"{', '.join(missing_fields)}"
            )


def optimize_hdw_count_derived_source_projection(layer_name, sql_text):
    """等价裁剪纯计数 HDW 派生表内部字段和未使用的外层 LEFT JOIN。"""
    if normalize_sql_identifier(layer_name) != 'HDW' or not sql_text:
        return ''

    body = extract_generated_layer_sql_body(sql_text)
    select_sql = strip_sql_statement_semicolon(extract_select_from_source_sql(body))
    if not select_sql:
        return ''
    metric_expression = extract_metric_expression_from_generated_layer_sql(sql_text, 'HDW_VALUE')
    if not is_pure_row_count_metric_expression(metric_expression):
        return ''

    source_select_sql = select_sql
    select_sql = drop_unused_left_joins_for_projected_expression(select_sql, metric_expression)

    inner_select, derived_alias, inner_start, inner_end = extract_top_level_derived_from_select_span(select_sql)
    if not inner_select or not derived_alias:
        return ''
    required_fields = derived_alias_required_fields_outside_inner_select(
        select_sql,
        derived_alias,
        inner_start,
        inner_end,
    )
    if not required_fields:
        return ''
    expression_map = extract_select_expression_map_from_select(inner_select)
    if missing_projection_fields(expression_map, required_fields):
        return ''
    pruned_inner_select = render_select_with_required_fields(inner_select, expression_map, required_fields)
    if not pruned_inner_select:
        return ''
    inner_changed = canonicalize_source_select_for_match(pruned_inner_select) != canonicalize_source_select_for_match(inner_select)
    outer_join_changed = canonicalize_source_select_for_match(select_sql) != canonicalize_source_select_for_match(source_select_sql)
    if not inner_changed and not outer_join_changed:
        return ''

    optimized_query = f"{select_sql[:inner_start + 1]}\n{pruned_inner_select}\n{select_sql[inner_end:]};"
    validate_generated_sql_syntax_quality(optimized_query, 'HDW')

    prefix = sql_text.strip().split('\n\n', 1)[0].strip() if sql_text.lstrip().startswith('-- =====') else '-- ===== HDW 层计算 SQL ====='
    optimized = (
        f"{prefix}\n"
        f"-- SQL性能优化：纯计数 HDW 脚本裁剪 DWS 落表未引用输出字段和未使用 LEFT JOIN\n\n"
        f"{optimized_query}"
    )
    return normalize_sql_identifier_quotes(optimized)


def drop_top_level_joins_matching(select_sql, should_drop_join):
    """Drop top-level JOIN clauses matched by predicate, preserving the rest of the SELECT."""
    if not select_sql:
        return ''
    span = find_select_clause_span(select_sql)
    if not span:
        return select_sql
    join_spans = iter_top_level_join_spans(select_sql, span[1])
    if not join_spans:
        return select_sql
    pieces = []
    cursor = 0
    changed = False
    for start, end in join_spans:
        pieces.append(select_sql[cursor:start])
        join_sql = select_sql[start:end]
        if should_drop_join(join_sql):
            changed = True
        else:
            pieces.append(join_sql)
        cursor = end
    pieces.append(select_sql[cursor:])
    return ''.join(pieces) if changed else select_sql


def medtech_lis_qctag_sample_outer_filters(final_select_sql):
    """Map FINAL CTE outer filters back to the LIS source fields used by the CTE."""
    if not final_select_sql:
        return []
    conditions = extract_top_level_where_conditions_from_select(final_select_sql)
    mapped_conditions = []
    for condition in conditions:
        normalized = re.sub(r'\s+', ' ', condition or '').strip().rstrip(';')
        upper = normalized.upper()
        if (
            'TMP_MEDTECH_LIS_QCTAG_SAMPLE_FINAL.IS_DEL' in upper
            and re.search(r'(?i)=\s*0\b', normalized)
        ):
            mapped_conditions.append("COALESCE(t.lake_del_flag, 0)::smallint = 0")
            continue
        encounter_match = re.search(
            r'(?is)\bTMP_MEDTECH_LIS_QCTAG_SAMPLE_FINAL\.ENCOUNTER_TYPE_CODE\s+IN\s*\((?P<values>.*?)\)\s*$',
            normalized,
        )
        if encounter_match:
            mapped_conditions.append(
                "CASE t.wardorregname\n"
                "WHEN '门诊' THEN '138138'\n"
                "WHEN '急诊' THEN '138139'\n"
                "WHEN '体检' THEN '138140'\n"
                "WHEN '住院' THEN '145235'\n"
                "WHEN '家床' THEN '145236'\n"
                "ELSE '138141'\n"
                f"END IN ({encounter_match.group('values').strip()})"
            )
            continue
        time_match = re.search(
            r'(?is)\bTMP_MEDTECH_LIS_QCTAG_SAMPLE_FINAL\.SIGN_AT\s+BETWEEN\s+(?P<start>.+?)\s+AND\s+(?P<end>.+?)\s*$',
            normalized,
        )
        if time_match:
            mapped_conditions.append(
                f"t.qssj BETWEEN {time_match.group('start').strip()} AND {time_match.group('end').strip()}"
            )
    return ordered_unique(mapped_conditions)


def optimize_medtech_lis_qctag_sample_ods_cte(layer_name, sql_text):
    """Rewrite MEDTECH_LIS_QCTAG_SAMPLE ODS CTE so date/type filters are applied before joins."""
    if normalize_sql_identifier(layer_name) != 'ODS' or not sql_text:
        return ''
    upper = (sql_text or '').upper()
    required_markers = (
        'MEDTECH_LIS_QCTAG_SAMPLE',
        'TMP_MEDTECH_LIS_QCTAG_SAMPLE_MAIN',
        'TMP_MEDTECH_LIS_QCTAG_SAMPLE_FINAL',
        'ODS_WN_LIS.DV_QT_SAMPLE_LIST',
    )
    if not all(marker in upper for marker in required_markers):
        return ''

    body = extract_generated_layer_sql_body(sql_text)
    cte_selects, final_select = extract_top_level_cte_selects(body)
    final_cte_select = cte_selects.get('TMP_MEDTECH_LIS_QCTAG_SAMPLE_FINAL', '')
    if not final_cte_select or not final_select:
        return ''
    if 'TMP_MEDTECH_LIS_QCTAG_SAMPLE_MAIN' not in final_select.upper():
        return ''

    metric_expression = extract_metric_expression_from_calculation_sql(final_select, ('ODS_VALUE',))
    if not metric_expression:
        return ''
    mapped_filters = medtech_lis_qctag_sample_outer_filters(final_select)
    if len(mapped_filters) < 3:
        return ''

    def should_drop(join_sql):
        join_upper = join_sql.upper()
        return (
            'TMP_MEDTECH_LIS_QCTAG_SAMPLE_MAIN' in join_upper
            or 'ODS_WN_LIS.SYS_DEPT' in join_upper
        )

    optimized_final_cte = drop_top_level_joins_matching(
        strip_sql_statement_semicolon(final_cte_select),
        should_drop,
    )
    if not optimized_final_cte or 'TMP_MEDTECH_LIS_QCTAG_SAMPLE_MAIN' in optimized_final_cte.upper():
        return ''
    for condition in mapped_filters:
        optimized_final_cte = append_sql_filter_condition(optimized_final_cte, condition)
    optimized_final_cte = strip_sql_statement_semicolon(optimized_final_cte)

    optimized_query = (
        f"SELECT {metric_expression} ODS_VALUE\n"
        "FROM (\n"
        f"{optimized_final_cte}\n"
        ") TMP_MEDTECH_LIS_QCTAG_SAMPLE_FINAL;"
    )
    validate_generated_sql_syntax_quality(optimized_query, 'ODS')

    prefix = sql_text.strip().split('\n\n', 1)[0].strip() if sql_text.lstrip().startswith('-- =====') else '-- ===== ODS 层计算 SQL ====='
    optimized = (
        f"{prefix}\n"
        "-- SQL性能优化：MEDTECH_LIS_QCTAG_SAMPLE 先按样本时间和就诊类型过滤，避免 TMP_MAIN 回连 Nested Loop\n\n"
        f"{optimized_query}"
    )
    return normalize_sql_identifier_quotes(optimized)


def parenthesize_outp_chemo_ods_base_filter(layer_name, sql_text):
    """Ensure OUTP_QCTAG_CHEMO_REC ODS base OR filter is grouped before outer AND filters."""
    if normalize_sql_identifier(layer_name) != 'ODS' or not sql_text:
        return ''
    upper = sql_text.upper()
    if (
        'OUTP_QCTAG_CHEMO_REC' not in upper
        or 'CHEMO_ORDER_COUNT' not in upper
        or 'ANTI_TUMOR_CONFIG_ORDER_COUNT' not in upper
    ):
        return ''

    base_filter_pattern = re.compile(
        r'(?is)(WHERE\s*)(?!\s*\()'
        r'(?P<left>COALESCE\s*\(\s*b\.chemo_order_count\s*,\s*0\s*\)\s*>\s*0)'
        r'\s+OR\s+'
        r'(?P<right>COALESCE\s*\(\s*b\.anti_tumor_config_order_count\s*,\s*0\s*\)\s*>\s*0)'
        r'(?P<after>\s+AND\b)'
    )

    def group_base_filter(match):
        return (
            f"{match.group(1)}("
            f"{match.group('left')} OR {match.group('right')}"
            f"){match.group('after')}"
        )

    fixed_sql, replacement_count = base_filter_pattern.subn(group_base_filter, sql_text, count=1)
    if replacement_count != 1:
        return ''
    return normalize_sql_identifier_quotes(fixed_sql)


def repair_old_datafactory_ods_sql_compatibility(layer_name, sql_text):
    """Fix small SQL compatibility issues in old DataFactory ODS reverse projections."""
    if normalize_sql_identifier(layer_name) != 'ODS' or not sql_text:
        return sql_text
    upper = sql_text.upper()
    if '旧 DATAFACTORY' not in upper and 'DATAFACTORY 子作业' not in upper:
        return sql_text

    fixed_sql = re.sub(r'(?i)(\b[0-9]+)(UNION\b)', r'\1\n\2', sql_text)
    if 'OUTP_QCTAG_OPER_REC' in upper:
        fixed_sql = re.sub(
            r'(?i)\bTMP_OUTP_QCTAG_OPER_REC_FINAL\.IS_DEL\s*=\s*0\b',
            "CAST(TMP_OUTP_QCTAG_OPER_REC_FINAL.IS_DEL AS text) = '0'",
            fixed_sql,
        )
    return normalize_sql_identifier_quotes(fixed_sql) if fixed_sql != sql_text else sql_text


def optimize_outp_qctag_shift_rec_ods(layer_name, sql_text):
    """Rewrite OUTP_QCTAG_SHIFT_REC ODS query to prefilter schedules before encounter aggregation."""
    if normalize_sql_identifier(layer_name) != 'ODS' or not sql_text:
        return ''
    upper = sql_text.upper()
    required_markers = (
        'OUTP_QCTAG_SHIFT_REC',
        'ODS_WIN60.OUTP_SCHEDULE',
        'ODS_WIN60.OUTPATIENT_ENCOUNTER',
        'B.SCHEDULED_DATE',
        'ACTUAL_START_AT',
        'NOON_START_TIME',
    )
    if not all(marker in upper for marker in required_markers):
        return ''
    body = extract_generated_layer_sql_body(sql_text)
    _cte_selects, final_select = extract_top_level_cte_selects(body)
    metric_expression = extract_metric_expression_from_calculation_sql(final_select or body, ('ODS_VALUE',))
    metric_upper = metric_expression.upper()
    if not (
        'ACTUAL_START_AT' in metric_upper
        and 'SCHEDULED_DATE' in metric_upper
        and 'NOON_START_TIME' in metric_upper
    ):
        return ''
    date_match = re.search(
        r'(?is)\bB\.SCHEDULED_DATE\s+BETWEEN\s+(?P<start>.+?)\s+AND\s+(?P<end>[^;\n]+)',
        sql_text,
    )
    if not date_match:
        return ''
    start_expr = date_match.group('start').strip()
    end_expr = date_match.group('end').strip()
    prefix = sql_text.strip().split('\n\n', 1)[0].strip() if sql_text.lstrip().startswith('--') else '-- ===== ODS 层计算 SQL ====='
    optimized_query = f"""
WITH s AS (
    SELECT
        OUTP_SCHEDULE.outp_sched_id AS schedule_id,
        OUTP_SCHEDULE.scheduled_date,
        OUTP_SCHEDULE.noon_start_time,
        OUTP_SCHEDULE.ess_id
    FROM ODS_WIN60.OUTP_SCHEDULE OUTP_SCHEDULE
    WHERE COALESCE(OUTP_SCHEDULE.is_del, OUTP_SCHEDULE.lake_del_flag, 0)::smallint = 0
      AND OUTP_SCHEDULE.outp_sched_id IS NOT NULL
      AND OUTP_SCHEDULE.scheduled_date IS NOT NULL
      AND OUTP_SCHEDULE.scheduled_date BETWEEN {start_expr} AND {end_expr}
),
ds AS (
    SELECT DISTINCT
        OUTP_DOCTOR_SCHEDULE.outp_sched_id,
        OUTP_DOCTOR_SCHEDULE.schedule_doctor_id
    FROM ODS_WIN60.OUTP_DOCTOR_SCHEDULE OUTP_DOCTOR_SCHEDULE
    INNER JOIN s ON s.schedule_id = OUTP_DOCTOR_SCHEDULE.outp_sched_id
    WHERE COALESCE(OUTP_DOCTOR_SCHEDULE.lake_del_flag, 0) = 0
),
va AS (
    SELECT
        OUTPATIENT_ENCOUNTER.enc_schedule_id,
        MIN(OUTPATIENT_ENCOUNTER.first_visited_at) AS actual_start_at
    FROM ODS_WIN60.OUTPATIENT_ENCOUNTER OUTPATIENT_ENCOUNTER
    INNER JOIN s ON s.schedule_id = OUTPATIENT_ENCOUNTER.enc_schedule_id
    WHERE COALESCE(OUTPATIENT_ENCOUNTER.lake_del_flag, 0) = 0
    GROUP BY OUTPATIENT_ENCOUNTER.enc_schedule_id
)
SELECT SUM(CASE
    WHEN va.actual_start_at IS NOT NULL
     AND va.actual_start_at <= (s.scheduled_date::date + COALESCE(NULLIF(s.noon_start_time, ''), '00:00')::time)
    THEN 1 ELSE 0
END) ODS_VALUE
FROM s
LEFT JOIN ds ON s.schedule_id = ds.outp_sched_id
LEFT JOIN va ON s.schedule_id = va.enc_schedule_id
WHERE COALESCE(CAST(ds.schedule_doctor_id AS varchar), CAST(s.ess_id AS varchar), 'NA') IS NOT NULL;
""".strip()
    validate_generated_sql_syntax_quality(optimized_query, 'ODS')
    optimized = (
        f"{prefix}\n"
        "-- SQL性能优化：OUTP_QCTAG_SHIFT_REC 先过滤排班日期，再聚合关联就诊记录\n\n"
        f"{optimized_query}"
    )
    return normalize_sql_identifier_quotes(optimized)


def optimize_outp_qctag_enc_ods(layer_name, sql_text):
    """Rewrite OUTP_QCTAG_ENC ODS metrics to filter visit dates before heavy EMR/diagnosis joins."""
    if normalize_sql_identifier(layer_name) != 'ODS' or not sql_text:
        return ''
    upper = sql_text.upper()
    required_markers = (
        'OUTP_QCTAG_ENC',
        'ODS_WIN60.OUTPATIENT_ENCOUNTER',
        'COALESCE(B.VISITED_AT, B.FIRST_VISITED_AT, B.SCHEDULED_AT)',
    )
    if not all(marker in upper for marker in required_markers):
        return ''

    body = extract_generated_layer_sql_body(sql_text)
    _cte_selects, final_select = extract_top_level_cte_selects(body)
    metric_expression = extract_metric_expression_from_calculation_sql(final_select or body, ('ODS_VALUE',))
    metric_upper = metric_expression.upper()
    metric_kind = ''
    if re.search(r'(?is)\bCOUNT\s*\(\s*DISTINCT\s+B\.ENCOUNTER_ID\s*\)', metric_expression):
        metric_kind = 'visit_count'
    elif 'B.SIGN_FLAG' in metric_upper and '病历|主诉|现病史|病史' in metric_expression:
        metric_kind = 'emr_record'
    elif 'B.ENCOUNTER_CAUSE' in metric_upper and 'B.REMARK' in metric_upper:
        metric_kind = 'std_dx'
    if not metric_kind:
        return ''

    date_match = re.search(
        r'(?is)COALESCE\s*\(\s*b\.visited_at\s*,\s*b\.first_visited_at\s*,\s*b\.scheduled_at\s*\)'
        r'\s+BETWEEN\s+(?P<start>.+?)\s+AND\s+(?P<end>[^;\n]+)',
        sql_text,
    )
    if not date_match:
        return ''
    start_expr = date_match.group('start').strip()
    end_expr = date_match.group('end').strip()
    prefix = sql_text.strip().split('\n\n', 1)[0].strip() if sql_text.lstrip().startswith('--') else '-- ===== ODS 层计算 SQL ====='

    enc_cte = f"""
WITH enc AS MATERIALIZED (
    SELECT
        CAST(oe.encounter_id AS varchar) AS encounter_id,
        CAST(oe.hospital_soid AS varchar) AS hospital_soid,
        oe.sign_flag,
        oe.encounter_cause,
        oe.memo,
        oe.remark,
        oe.visited_dept_id,
        oe.enc_dept_id
    FROM ODS_WIN60.OUTPATIENT_ENCOUNTER oe
    WHERE COALESCE(oe.lake_del_flag, 0) = 0
      AND COALESCE(oe.is_del, oe.lake_del_flag, 0)::smallint = 0
      AND oe.encounter_id IS NOT NULL
      AND COALESCE(oe.visited_at, oe.first_visited_at, oe.scheduled_at) BETWEEN {start_expr} AND {end_expr}
)""".strip()

    if metric_kind == 'visit_count':
        optimized_query = f"""
{enc_cte}
SELECT COUNT(DISTINCT enc.encounter_id) ODS_VALUE
FROM enc;
""".strip()
    elif metric_kind == 'std_dx':
        optimized_query = f"""
{enc_cte},
direct_hit AS (
    SELECT enc.encounter_id
    FROM enc
    WHERE COALESCE(enc.encounter_cause, '') <> ''
       OR COALESCE(enc.remark, '') <> ''
),
dx_hit AS (
    SELECT DISTINCT enc.encounter_id
    FROM enc
    INNER JOIN ODS_WIN60.DIAGNOSIS_ENCOUNTER de
      ON CAST(de.encounter_id AS varchar) = enc.encounter_id
     AND CAST(de.hospital_soid AS varchar) = enc.hospital_soid
    INNER JOIN ODS_WIN60.DIAGNOSIS_PRINCIPAL dp
      ON dp.diagnosis_encounter_id = de.diagnosis_encounter_id
     AND CAST(dp.hospital_soid AS varchar) = CAST(de.hospital_soid AS varchar)
    WHERE COALESCE(de.lake_del_flag, 0) = 0
      AND COALESCE(de.is_del, 0) = 0
      AND COALESCE(dp.lake_del_flag, 0) = 0
      AND COALESCE(dp.is_del, 0) = 0
      AND NULLIF(TRIM(COALESCE(CAST(dp.diagnosis_code AS varchar), '')), '') IS NOT NULL
)
SELECT COUNT(DISTINCT encounter_id) ODS_VALUE
FROM (
    SELECT encounter_id FROM direct_hit
    UNION
    SELECT encounter_id FROM dx_hit
) hits;
""".strip()
    else:
        optimized_query = f"""
{enc_cte},
direct_hit AS (
    SELECT DISTINCT enc.encounter_id
    FROM enc
    LEFT JOIN ODS_WIN60.ORGANIZATION visited_dept
      ON enc.visited_dept_id = visited_dept.org_id
     AND enc.hospital_soid = CAST(visited_dept.hospital_soid AS varchar)
    LEFT JOIN ODS_WIN60.ORGANIZATION enc_dept
      ON enc.enc_dept_id = enc_dept.org_id
     AND enc.hospital_soid = CAST(enc_dept.hospital_soid AS varchar)
    WHERE COALESCE(enc.sign_flag, 0) <> 0
       OR COALESCE(enc.encounter_cause, '') || ' ' || COALESCE(enc.memo, '') || ' ' ||
          COALESCE(enc.remark, '') || ' ' || COALESCE(enc_dept.org_name, '') || ' ' ||
          COALESCE(visited_dept.org_name, '') ~ '(病历|主诉|现病史|病史)'
),
emr_hit AS (
    SELECT DISTINCT enc.encounter_id
    FROM enc
    INNER JOIN ODS_WIN60.EMR_SET es
      ON CAST(es.encounter_id AS varchar) = enc.encounter_id
     AND CAST(es.hospital_soid AS varchar) = enc.hospital_soid
    INNER JOIN ODS_WIN60.OUTP_EMR_SECTION sec
      ON sec.emr_id = es.emr_id
     AND CAST(sec.hospital_soid AS varchar) = CAST(es.hospital_soid AS varchar)
    WHERE COALESCE(es.lake_del_flag, 0) = 0
      AND COALESCE(es.is_del, 0) = 0
      AND COALESCE(sec.lake_del_flag, 0) = 0
      AND COALESCE(sec.is_del, 0) = 0
      AND (
          NULLIF(TRIM(COALESCE(sec.emr_section_plain_text, '')), '') IS NOT NULL
          OR NULLIF(TRIM(COALESCE(sec.emr_section_content, '')), '') IS NOT NULL
          OR NULLIF(TRIM(COALESCE(sec.emr_section_name, '')), '') IS NOT NULL
          OR NULLIF(TRIM(COALESCE(sec.emr_section_display_name, '')), '') IS NOT NULL
      )
),
dx_regex_hit AS (
    SELECT DISTINCT ON (de.encounter_id, de.hospital_soid)
        CAST(de.encounter_id AS varchar) AS encounter_id,
        CAST(dp.diagnosis_code AS varchar) AS diagnosis_code,
        dp.diagnosis_desc
    FROM enc
    INNER JOIN ODS_WIN60.DIAGNOSIS_ENCOUNTER de
      ON CAST(de.encounter_id AS varchar) = enc.encounter_id
     AND CAST(de.hospital_soid AS varchar) = enc.hospital_soid
    INNER JOIN ODS_WIN60.DIAGNOSIS_PRINCIPAL dp
      ON dp.diagnosis_encounter_id = de.diagnosis_encounter_id
     AND CAST(dp.hospital_soid AS varchar) = CAST(de.hospital_soid AS varchar)
    WHERE COALESCE(de.lake_del_flag, 0) = 0
      AND COALESCE(de.is_del, 0) = 0
      AND COALESCE(dp.lake_del_flag, 0) = 0
      AND COALESCE(dp.is_del, 0) = 0
      AND NULLIF(TRIM(COALESCE(CAST(dp.diagnosis_code AS varchar), '')), '') IS NOT NULL
    ORDER BY de.encounter_id, de.hospital_soid, COALESCE(dp.seq_no, 999999), dp.diagnosis_date NULLS LAST, dp.diagnosis_principal_id
)
SELECT COUNT(DISTINCT encounter_id) ODS_VALUE
FROM (
    SELECT encounter_id FROM direct_hit
    UNION
    SELECT encounter_id FROM emr_hit
    UNION
    SELECT encounter_id
    FROM dx_regex_hit
    WHERE COALESCE(diagnosis_code, '') || ' ' || COALESCE(diagnosis_desc, '') ~ '(病历|主诉|现病史|病史)'
) hits;
""".strip()

    validate_generated_sql_syntax_quality(optimized_query, 'ODS')
    optimized = (
        f"{prefix}\n"
        "-- SQL性能优化：OUTP_QCTAG_ENC 先过滤门诊就诊日期，再半连接 EMR/诊断明细\n\n"
        f"{optimized_query}"
    )
    return normalize_sql_identifier_quotes(optimized)


def optimize_generated_sql_performance(layer_name, sql_text, db_config=None):
    """对每层生成结果执行可证明等价的性能优化，识别不到则返回原 SQL。"""
    if not sql_text or not sql_performance_optimization_enabled(db_config):
        return sql_text
    working_sql = repair_old_datafactory_ods_sql_compatibility(layer_name, sql_text)
    optimized = optimize_old_datafactory_flag_cte_to_dedup_count(layer_name, working_sql)
    if not optimized:
        optimized = optimize_flag_chain_ods_to_single_base(layer_name, working_sql)
    if not optimized:
        optimized = collapse_union_main_with_base_consumer(layer_name, working_sql)
    if not optimized:
        optimized = prune_neu_ods_cte_dependencies(layer_name, working_sql)
    if not optimized:
        optimized = optimize_medtech_lis_qctag_sample_ods_cte(layer_name, working_sql)
    if not optimized:
        optimized = optimize_outp_qctag_shift_rec_ods(layer_name, working_sql)
    if not optimized:
        optimized = optimize_outp_qctag_enc_ods(layer_name, working_sql)
    if not optimized:
        optimized = parenthesize_outp_chemo_ods_base_filter(layer_name, working_sql)
    if not optimized:
        optimized = optimize_hdw_count_derived_source_projection(layer_name, working_sql)
    return optimized or working_sql


def build_projection_source_select_for_hdw_table(
    source_sql,
    target_table,
    required_fields=None,
    datafactory_source_map=None,
    force_refresh_datafactory_dependencies=False,
    refresh_context=None,
):
    """把 HDW 表 source_sql 转成输出 HDW 字段的可嵌入 SELECT。"""
    def clean_source_select(select_sql):
        return strip_sql_statement_semicolon(
            strip_increment_placeholder_conditions(select_sql)
        )

    cte_source_select = ''
    if required_fields:
        cte_source_select = build_pruned_temp_cte_source_select(
            source_sql,
            target_table,
            required_fields,
            datafactory_source_map=datafactory_source_map,
            force_refresh_datafactory_dependencies=force_refresh_datafactory_dependencies,
            refresh_context=refresh_context,
        )
    if not cte_source_select:
        cte_source_select = build_temp_cte_source_select(source_sql, target_table)
    if cte_source_select:
        return clean_source_select(cte_source_select)

    source_select = extract_select_from_insert_target(source_sql, target_table)
    if not source_select or select_uses_temp_sources(source_select):
        return ''
    if not extract_schema_aware_ods_table_refs(source_select):
        return ''

    expression_map = extract_select_expression_map(source_sql, target_table)
    span = find_select_clause_span(source_select)
    if not expression_map or not span:
        return clean_source_select(source_select)

    if required_fields:
        if not missing_projection_fields(expression_map, required_fields):
            projected_select = render_select_with_required_fields(source_select, expression_map, required_fields)
            if projected_select:
                return clean_source_select(projected_select)

    select_items = [
        f"    {source_expr} AS {field}"
        for field, source_expr in expression_map.items()
        if source_expr
    ]
    if not select_items:
        return clean_source_select(source_select)
    tail = source_select[span[1]:].strip().rstrip(';')
    return clean_source_select("SELECT\n" + ",\n".join(select_items) + "\n" + tail)


def extract_hdw_required_fields_by_alias(hdw_select_sql, metric_expression, source_aliases):
    """从 HDW_VALUE、JOIN 和 WHERE 中提取每个 HDW 表别名需要输出的字段。"""
    alias_set = {alias.upper() for alias in (source_aliases or []) if alias}
    required = {alias: [] for alias in alias_set}

    def add_refs(sql_text):
        for qualifier, field in re.findall(
            r'\b([A-Z_][A-Z0-9_]*)\.([A-Z_][A-Z0-9_]*)\b',
            sql_text or '',
            re.IGNORECASE,
        ):
            qualifier = qualifier.upper()
            if qualifier in alias_set:
                required[qualifier].append(field.upper())

    add_refs(metric_expression)
    span = find_select_clause_span(hdw_select_sql)
    if span:
        for start, end in iter_top_level_join_spans(hdw_select_sql, span[1]):
            join_sql = hdw_select_sql[start:end]
            join_alias = parse_top_level_join_alias(join_sql)
            if join_alias and join_alias.upper() in alias_set:
                add_refs(join_sql)
        for condition in extract_top_level_where_conditions_from_select(hdw_select_sql):
            add_refs(condition)
    return {
        alias: ordered_unique_upper(fields)
        for alias, fields in required.items()
    }


def build_exact_target_rows_ods_query(
    hdw_sql,
    hdw_measure_expression,
    hdw_main_table,
    hdw_main_alias,
    source_sql,
    required_fields,
    datafactory_source_map=None,
    force_refresh_datafactory_dependencies=False,
    refresh_context=None,
):
    """在唯一 DF 最终投影上物化 TARGET_ROWS，再应用 HDW 度量和过滤。"""
    required_fields = ordered_unique_upper(required_fields or [])
    if not hdw_sql or not hdw_measure_expression or not required_fields:
        return ''
    exact_expressions = resolve_unique_target_projection_expressions(
        source_sql,
        hdw_main_table,
        required_fields,
    )
    if set(exact_expressions) != set(required_fields):
        return ''

    source_select = build_projection_source_select_for_hdw_table(
        source_sql,
        hdw_main_table,
        required_fields=required_fields,
        datafactory_source_map=datafactory_source_map,
        force_refresh_datafactory_dependencies=force_refresh_datafactory_dependencies,
        refresh_context=refresh_context,
    )
    if not source_select:
        return ''
    support_cte_defs, final_select = split_cte_prefixed_select(source_select)
    if not final_select:
        return ''
    existing_cte_names = {
        normalize_sql_identifier(name)
        for name in extract_top_level_cte_selects(source_select)[0]
    }
    target_rows_name = 'TARGET_ROWS'
    if target_rows_name in existing_cte_names:
        return ''

    target_rows_cte = f"{target_rows_name} AS (\n{final_select}\n)"
    projected_fields = ",\n".join(
        f"    {target_rows_name}.{field} AS {field}"
        for field in required_fields
    )
    target_rows_select = (
        "WITH " + ",\n".join(support_cte_defs + [target_rows_cte]) + "\n"
        "SELECT\n"
        f"{projected_fields}\n"
        f"FROM {target_rows_name} {target_rows_name}"
    )

    metric_expression = hdw_measure_expression
    source_qualifiers = ordered_unique_upper([hdw_main_alias, hdw_main_table])
    for qualifier in sorted(source_qualifiers, key=len, reverse=True):
        metric_expression = re.sub(
            rf'\b{re.escape(qualifier)}\.([A-Z_][A-Z0-9_]*)\b',
            lambda match: f"{target_rows_name}.{match.group(1)}",
            metric_expression,
            flags=re.IGNORECASE,
        )
    if any(expression_has_qualifier(metric_expression, qualifier) for qualifier in source_qualifiers):
        return ''

    query = render_metric_sql_from_source_select(
        target_rows_select,
        metric_expression,
        'ODS_VALUE',
        strip_grouping=True,
        strip_query_scope_filters=True,
    )
    if not query:
        return ''
    projected_conditions = project_generated_layer_where_conditions_to_output_fields(
        hdw_sql,
        hdw_main_table,
        upstream_alias=hdw_main_alias,
        output_fields=required_fields,
        output_alias=target_rows_name,
    )
    if projected_conditions is None:
        return ''
    for condition in projected_conditions:
        query = append_sql_filter_condition(query, condition)
    return strip_sql_statement_semicolon(query) + ';'


def replace_hdw_alias_refs_with_source_ctes(expression, alias_to_source_cte):
    """把 HDW 表别名字段引用替换为对应 ODS 源 CTE 字段引用。"""
    result = expression or ''
    for alias, source_cte in sorted(alias_to_source_cte.items(), key=lambda item: len(item[0]), reverse=True):
        if not alias or not source_cte:
            continue
        result = re.sub(
            rf'\b{re.escape(alias)}\.([A-Z_][A-Z0-9_]*)\b',
            lambda match, cte=source_cte: f"{cte}.{match.group(1)}",
            result,
            flags=re.IGNORECASE,
        )
    return result


def extract_hdw_referenced_aliases(hdw_select_sql, metric_expression, main_alias):
    """按 HDW SQL 中实际引用的字段选择需要追溯的表别名。"""
    alias_to_table, _table_to_alias = extract_table_alias_map(hdw_select_sql)
    top_alias_to_table, _top_table_to_alias = extract_top_level_table_alias_map(hdw_select_sql)
    alias_to_table.update(top_alias_to_table)
    referenced = []
    if main_alias:
        referenced.append(main_alias)
    referenced.extend(extract_expression_qualifiers(metric_expression))
    for condition in extract_top_level_where_conditions_from_select(hdw_select_sql):
        referenced.extend(extract_expression_qualifiers(condition))

    join_order = []
    span = find_select_clause_span(hdw_select_sql)
    if span:
        for start, end in iter_top_level_join_spans(hdw_select_sql, span[1]):
            join_alias = parse_top_level_join_alias(hdw_select_sql[start:end])
            if join_alias:
                join_order.append(join_alias)

    ordered = []
    for alias in ordered_unique_upper(referenced):
        if alias in alias_to_table:
            ordered.append(alias)
    ordered_set = set(ordered)
    for alias in join_order:
        if alias in ordered_set:
            continue
        if alias in referenced and alias in alias_to_table:
            ordered.append(alias)
            ordered_set.add(alias)
    return ordered


def extract_top_level_derived_join_map(hdw_select_sql):
    """提取 HDW 顶层派生 JOIN，按派生别名索引。"""
    derived_joins = {}
    span = find_select_clause_span(hdw_select_sql)
    if not span:
        return derived_joins
    for start, end in iter_top_level_join_spans(hdw_select_sql, span[1]):
        parsed = parse_top_level_derived_join(hdw_select_sql[start:end])
        alias = (parsed or {}).get('alias', '').upper()
        if alias:
            derived_joins[alias] = parsed
    return derived_joins


def resolve_hdw_alias_projection_source(
    hdw_alias,
    alias_to_table,
    hdw_main_table,
    hdw_source_sql,
    extract_logic,
    datafactory_source_map=None,
    force_refresh_datafactory_dependencies=False,
    refresh_context=None,
):
    """为 HDW 表别名获取可证明的 source_sql，支持旧 DF 受控别名。"""
    source_table = alias_to_table.get((hdw_alias or '').upper(), (hdw_alias or '').upper())
    if source_table == (hdw_main_table or '').upper() and hdw_source_sql:
        return {
            'hdw_alias': hdw_alias,
            'hdw_table': source_table,
            'source_target_table': source_table,
            'source_sql': hdw_source_sql,
            'origin': 'main',
        }

    mapping = (extract_logic or {}).get(source_table.upper(), {})
    source_sql = mapping.get('source_sql', '')
    if source_sql:
        return {
            'hdw_alias': hdw_alias,
            'hdw_table': source_table,
            'source_target_table': source_table,
            'source_sql': source_sql,
            'origin': 'extract_logic',
        }

    source_sql = known_view_source_sql(source_table)
    if source_sql:
        return {
            'hdw_alias': hdw_alias,
            'hdw_table': source_table,
            'source_target_table': source_table,
            'source_sql': source_sql,
            'origin': 'builtin_view_definition',
        }

    datafactory_table, datafactory_sql, _source_map = resolve_datafactory_source_sql_for_hdw_table(
        source_table,
        datafactory_source_map=datafactory_source_map,
        force_refresh=force_refresh_datafactory_dependencies,
        refresh_context=refresh_context,
    )
    if datafactory_sql:
        return {
            'hdw_alias': hdw_alias,
            'hdw_table': source_table,
            'source_target_table': datafactory_table,
            'source_sql': datafactory_sql,
            'origin': 'datafactory',
        }
    return {
        'hdw_alias': hdw_alias,
        'hdw_table': source_table,
        'source_target_table': source_table,
        'source_sql': '',
        'origin': '',
    }


def extract_join_type_from_join_sql(join_sql):
    match = re.match(
        r'\s*((?:LEFT|RIGHT|INNER|FULL)\s+JOIN|JOIN)\b',
        join_sql or '',
        re.IGNORECASE,
    )
    return re.sub(r'\s+', ' ', match.group(1).upper()) if match else 'JOIN'


def projected_expression_has_unresolved_hdw_aliases(expression, hdw_aliases):
    return any(expression_has_qualifier(expression, alias) for alias in hdw_aliases if alias)


def normalize_source_cte_join_condition_types(condition, source_cte_aliases):
    """多源 ODS CTE JOIN 键来自不同旧 DF 链路时，统一按 varchar 比较。"""
    aliases = ordered_unique_upper(source_cte_aliases or [])
    if not condition or len(aliases) < 2:
        return condition
    alias_pattern = '|'.join(re.escape(alias) for alias in aliases)
    operand = rf'(?:{alias_pattern})\.[A-Z_][A-Z0-9_]*'
    pattern = re.compile(
        rf'\b(?P<left>{operand})\s*=\s*(?P<right>{operand})\b',
        re.IGNORECASE,
    )

    def replace(match):
        left = match.group('left')
        right = match.group('right')
        return f"CAST({left} AS varchar) = CAST({right} AS varchar)"

    return pattern.sub(replace, condition)


def expand_derived_alias_field_references_once(expression, derived_alias, derived_select_sql):
    """只展开指定派生别名的一层输出字段，不继续追到内层表。"""
    derived_alias = normalize_sql_identifier(derived_alias)
    if not expression or not derived_alias or not derived_select_sql:
        return expression
    expression_map = extract_select_expression_map_from_select(derived_select_sql)
    if not expression_map:
        return expression

    def replace_field(match):
        qualifier = normalize_sql_identifier(match.group(1))
        field = normalize_sql_identifier(match.group(2))
        if qualifier != derived_alias:
            return match.group(0)
        source_expression = expression_map.get(field)
        if not source_expression:
            return match.group(0)
        return f"({source_expression})"

    expanded = re.sub(
        r'\b([A-Z_][A-Z0-9_]*)\.([A-Z_][A-Z0-9_]*)\b',
        replace_field,
        expression,
        flags=re.IGNORECASE,
    )
    return simplify_redundant_expression_parentheses(expanded)


def candidate_hdw_tables_from_derived_select(derived_select_sql):
    """按派生 SELECT 中的可见顺序列出可能承接输出字段的真实 HDW 表。"""
    candidates = []

    def add_candidate(table_name):
        table_name = normalize_sql_identifier(table_name)
        if (
            not table_name
            or table_name in candidates
            or is_temp_table_ref('', table_name)
            or table_name.startswith(('DWS_', 'ADS_', 'DIM_'))
        ):
            return
        candidates.append(table_name)

    add_candidate(extract_source_table_from_select(derived_select_sql))
    alias_to_table, _table_to_alias = extract_table_alias_map(derived_select_sql)
    top_derived_aliases = extract_top_level_derived_aliases(derived_select_sql)
    for alias, table_name in alias_to_table.items():
        alias = normalize_sql_identifier(alias)
        table_name = normalize_sql_identifier(table_name)
        if alias in top_derived_aliases or table_name in top_derived_aliases:
            continue
        add_candidate(table_name)
    return candidates


def candidate_aliases_for_table(select_sql, table_name):
    """返回 SELECT 中引用指定真实表的别名，保留表名自身兜底。"""
    table_name = normalize_sql_identifier(table_name)
    aliases = [table_name] if table_name else []
    alias_to_table, _table_to_alias = extract_table_alias_map(select_sql)
    for alias, mapped_table in alias_to_table.items():
        if normalize_sql_identifier(mapped_table) == table_name:
            aliases.append(normalize_sql_identifier(alias))
    return ordered_unique_upper(aliases)


def build_projection_source_select_for_derived_join_required_fields(
    derived_select_sql,
    required_fields,
    extract_logic,
    datafactory_source_map=None,
    force_refresh_datafactory_dependencies=False,
    refresh_context=None,
):
    """派生 JOIN 首来源为子查询时，按所需字段回到真实 HDW source_sql 生成 ODS SELECT。"""
    required_fields = ordered_unique_upper(required_fields or [])
    if not derived_select_sql or not required_fields:
        return ''

    where_conditions = [
        condition
        for condition in extract_top_level_where_conditions_from_select(derived_select_sql)
        if not contains_increment_filter_condition(condition)
        and not contains_query_scope_filter_condition(condition)
    ]
    for source_table in candidate_hdw_tables_from_derived_select(derived_select_sql):
        source_info = resolve_hdw_alias_projection_source(
            source_table,
            {source_table: source_table},
            '',
            '',
            extract_logic,
            datafactory_source_map=datafactory_source_map,
            force_refresh_datafactory_dependencies=force_refresh_datafactory_dependencies,
            refresh_context=refresh_context,
        )
        source_sql = source_info.get('source_sql', '')
        source_target_table = source_info.get('source_target_table', '')
        if not source_sql or not source_target_table:
            continue
        source_select = build_projection_source_select_for_hdw_table(
            source_sql,
            source_target_table,
            required_fields=required_fields,
            datafactory_source_map=datafactory_source_map,
            force_refresh_datafactory_dependencies=force_refresh_datafactory_dependencies,
            refresh_context=refresh_context,
        )
        _cte_defs, final_select = split_cte_prefixed_select(source_select)
        if not final_select:
            continue
        output_map = extract_select_expression_map_from_select(final_select)
        if missing_projection_fields(output_map, required_fields):
            continue
        _final_alias_to_table, final_table_to_alias = extract_table_alias_map(final_select)

        projected_conditions = []
        candidate_aliases = candidate_aliases_for_table(derived_select_sql, source_table)
        for raw_condition in where_conditions:
            raw_qualifiers = set(extract_expression_qualifiers(raw_condition))
            if raw_qualifiers and not raw_qualifiers.intersection(candidate_aliases):
                continue
            projected_condition = ''
            for source_alias in candidate_aliases:
                candidate_condition = project_expression_through_extract_sql(
                    raw_condition,
                    source_target_table,
                    source_sql,
                    upstream_alias=source_alias,
                )
                candidate_condition = simplify_metric_case_conditions(candidate_condition)
                candidate_condition = simplify_redundant_expression_parentheses(candidate_condition)
                candidate_condition = normalize_expression_tables_to_aliases(candidate_condition, final_table_to_alias)
                unresolved = [
                    qualifier
                    for qualifier in candidate_aliases + [source_target_table, source_table]
                    if expression_has_qualifier(candidate_condition, qualifier)
                ]
                if (
                    candidate_condition
                    and not unresolved
                    and projected_expression_visible_in_top_level_scope(final_select, candidate_condition)
                ):
                    projected_condition = candidate_condition
                    break
            if not projected_condition:
                continue
            projected_conditions.append(projected_condition)

        for projected_condition in ordered_unique(projected_conditions):
            source_select = append_sql_filter_condition(source_select, projected_condition)
        return source_select
    return ''


def build_nested_top_derived_multi_source_ods_query(
    hdw_select_sql,
    hdw_measure_expression,
    hdw_main_table,
    hdw_source_sql,
    extract_logic,
    datafactory_source_map=None,
    force_refresh_datafactory_dependencies=False,
    refresh_context=None,
):
    """外层 HDW 只有一个派生别名时，递归到该派生表内部的真实多源 JOIN。"""
    top_inner_select, top_derived_alias = extract_top_level_derived_from_select(hdw_select_sql)
    if not top_inner_select or not top_derived_alias:
        return ''

    nested_metric = expand_derived_alias_field_references_once(
        hdw_measure_expression,
        top_derived_alias,
        top_inner_select,
    )
    nested_metric = simplify_redundant_expression_parentheses(nested_metric)
    if (
        not nested_metric
        or nested_metric == hdw_measure_expression
        or expression_has_qualifier(nested_metric, top_derived_alias)
    ):
        return ''

    def build_single_derived_chain_query():
        inner_metric = extract_metric_expression_from_calculation_sql(top_inner_select, 'HDW_METRIC_VALUE') or nested_metric
        source_select = top_inner_select
        derived_chain_selects = [top_inner_select]
        for _depth in range(4):
            next_select, _next_alias = extract_top_level_derived_from_select(source_select)
            if not next_select:
                break
            source_select = next_select
            derived_chain_selects.append(source_select)
        if source_select == top_inner_select:
            return ''

        expanded_metric = inner_metric
        for chain_select in derived_chain_selects:
            expanded_metric = expand_derived_field_references(expanded_metric, chain_select)
        expanded_metric = simplify_redundant_expression_parentheses(expanded_metric)
        if not expanded_metric:
            return ''

        span = find_select_clause_span(source_select)
        if not span:
            return ''
        from_start = find_top_level_keyword(source_select, span[1], (r'\bFROM\b',))
        if from_start == -1:
            return ''

        nested_select = (
            f"SELECT {strip_balanced_outer_parentheses(expanded_metric)} HDW_VALUE\n"
            f"{source_select[from_start:].strip().rstrip(';')};"
        )
        seen_conditions = set()
        for condition_select in (hdw_select_sql, top_inner_select):
            for raw_condition in extract_top_level_where_conditions_from_select(condition_select):
                projected_condition = raw_condition
                for chain_select in [condition_select] + derived_chain_selects:
                    projected_condition = expand_derived_field_references(projected_condition, chain_select)
                projected_condition = simplify_redundant_expression_parentheses(projected_condition)
                if not projected_condition:
                    continue
                normalized_condition = re.sub(
                    r'\s+',
                    ' ',
                    strip_balanced_outer_parentheses(projected_condition).strip(),
                ).upper()
                if normalized_condition in {'1 = 1', 'TRUE'}:
                    continue
                condition_key = normalize_filter_condition_for_compare(projected_condition)
                if condition_key in seen_conditions:
                    continue
                seen_conditions.add(condition_key)
                nested_select = append_sql_filter_condition(nested_select, projected_condition)

        return build_multi_source_ods_query_from_hdw_projection(
            nested_select,
            expanded_metric,
            hdw_main_table,
            normalize_sql_identifier(hdw_main_table),
            hdw_source_sql,
            extract_logic,
            datafactory_source_map=datafactory_source_map,
            force_refresh_datafactory_dependencies=force_refresh_datafactory_dependencies,
            refresh_context=refresh_context,
            _allow_nested_top_derived=False,
        )

    if len(extract_top_level_derived_aliases(top_inner_select)) < 2:
        return build_single_derived_chain_query()

    span = find_select_clause_span(top_inner_select)
    if not span:
        return ''
    from_start = find_top_level_keyword(top_inner_select, span[1], (r'\bFROM\b',))
    if from_start == -1:
        return ''
    nested_select = (
        f"SELECT {strip_balanced_outer_parentheses(nested_metric)} HDW_VALUE\n"
        f"{top_inner_select[from_start:].strip().rstrip(';')};"
    )
    seen_conditions = set()
    for raw_condition in extract_top_level_where_conditions_from_select(hdw_select_sql):
        projected_condition = expand_derived_alias_field_references_once(
            raw_condition,
            top_derived_alias,
            top_inner_select,
        )
        projected_condition = simplify_redundant_expression_parentheses(projected_condition)
        if not projected_condition or expression_has_qualifier(projected_condition, top_derived_alias):
            return ''
        normalized_condition = re.sub(
            r'\s+',
            ' ',
            strip_balanced_outer_parentheses(projected_condition).strip(),
        ).upper()
        if normalized_condition in {'1 = 1', 'TRUE'}:
            continue
        condition_key = normalize_filter_condition_for_compare(projected_condition)
        if condition_key in seen_conditions:
            continue
        seen_conditions.add(condition_key)
        nested_select = append_sql_filter_condition(nested_select, projected_condition)

    return build_multi_source_ods_query_from_hdw_projection(
        nested_select,
        nested_metric,
        hdw_main_table,
        '',
        hdw_source_sql,
        extract_logic,
        datafactory_source_map=datafactory_source_map,
        force_refresh_datafactory_dependencies=force_refresh_datafactory_dependencies,
        refresh_context=refresh_context,
        _allow_nested_top_derived=False,
    )


def build_multi_source_ods_query_from_hdw_projection(
    hdw_sql,
    hdw_measure_expression,
    hdw_main_table,
    hdw_main_alias,
    hdw_source_sql,
    extract_logic,
    datafactory_source_map=None,
    force_refresh_datafactory_dependencies=False,
    refresh_context=None,
    _allow_nested_top_derived=True,
):
    """按 HDW SQL 实际依赖的多张表逐层追溯，组合生成 ODS 查询。"""
    hdw_select_sql = extract_select_from_source_sql(strip_sql_line_comments(hdw_sql or ''))
    if not hdw_select_sql or not hdw_measure_expression:
        return ''

    alias_to_table, _table_to_alias = extract_table_alias_map(hdw_select_sql)
    top_alias_to_table, _top_table_to_alias = extract_top_level_table_alias_map(hdw_select_sql)
    alias_to_table.update(top_alias_to_table)
    derived_join_by_alias = extract_top_level_derived_join_map(hdw_select_sql)
    main_alias = (hdw_main_alias or hdw_main_table or '').upper()
    top_inner_select, top_derived_alias = extract_top_level_derived_from_select(hdw_select_sql)
    top_derived_main_alias = ''
    top_derived_main_select = ''
    if (
        top_derived_alias
        and top_derived_alias in extract_top_level_derived_aliases(hdw_select_sql)
        and hdw_main_table
        and normalize_sql_identifier(hdw_main_table) in select_source_tables(top_inner_select)
    ):
        main_alias = top_derived_alias.upper()
        alias_to_table[main_alias] = normalize_sql_identifier(hdw_main_table)
        top_derived_main_alias = main_alias
        top_derived_main_select = top_inner_select
    source_aliases = extract_hdw_referenced_aliases(hdw_select_sql, hdw_measure_expression, main_alias)
    if len(source_aliases) < 2:
        if _allow_nested_top_derived:
            nested_query = build_nested_top_derived_multi_source_ods_query(
                hdw_select_sql,
                hdw_measure_expression,
                hdw_main_table,
                hdw_source_sql,
                extract_logic,
                datafactory_source_map=datafactory_source_map,
                force_refresh_datafactory_dependencies=force_refresh_datafactory_dependencies,
                refresh_context=refresh_context,
            )
            if nested_query:
                return nested_query
        return ''
    required_fields_by_alias = extract_hdw_required_fields_by_alias(
        hdw_select_sql,
        hdw_measure_expression,
        source_aliases,
    )

    support_cte_defs = []
    source_cte_defs = []
    alias_to_source_cte = {}
    final_selects_by_alias = {}

    def project_top_derived_main_select(inner_select, raw_source_cte, required_fields):
        expression_map = extract_select_expression_map_from_select(inner_select)
        if not expression_map:
            return ''
        required_fields = ordered_unique_upper(required_fields or list(expression_map.keys()))
        if missing_projection_fields(expression_map, required_fields):
            return ''
        inner_alias_to_table, _inner_table_to_alias = extract_table_alias_map(inner_select)
        main_qualifiers = ordered_unique_upper(
            [hdw_main_table]
            + [
                alias
                for alias, table in inner_alias_to_table.items()
                if normalize_sql_identifier(table) == normalize_sql_identifier(hdw_main_table)
            ]
        )
        select_items = []
        for field in required_fields:
            source_expr = expression_map.get(field)
            if not source_expr:
                return ''
            projected_expr = rewrite_qualifier_refs(source_expr, main_qualifiers, raw_source_cte)
            unresolved = [
                qualifier
                for qualifier in extract_expression_qualifiers(projected_expr)
                if qualifier.upper() != raw_source_cte.upper()
            ]
            if unresolved:
                return ''
            select_items.append(f"    {projected_expr} AS {field}")
        return "SELECT\n" + ",\n".join(select_items) + f"\nFROM {raw_source_cte} {raw_source_cte}"

    def top_derived_main_source_required_fields(inner_select, required_fields):
        expression_map = extract_select_expression_map_from_select(inner_select)
        if not expression_map:
            return required_fields
        inner_alias_to_table, _inner_table_to_alias = extract_table_alias_map(inner_select)
        main_qualifiers = set(ordered_unique_upper(
            [hdw_main_table]
            + [
                alias
                for alias, table in inner_alias_to_table.items()
                if normalize_sql_identifier(table) == normalize_sql_identifier(hdw_main_table)
            ]
        ))
        source_fields = []
        for field in ordered_unique_upper(required_fields or []):
            source_expr = expression_map.get(field)
            if not source_expr:
                source_fields.append(field)
                continue
            for ref in extract_qualified_field_refs(source_expr):
                qualifier, source_field = ref.split('.', 1)
                if qualifier.upper() in main_qualifiers:
                    source_fields.append(source_field)
            simple_ref = parse_simple_field_reference(source_expr)
            if simple_ref and simple_ref[0].upper() in main_qualifiers:
                source_fields.append(simple_ref[1])
        return ordered_unique_upper(source_fields or required_fields)

    for hdw_alias in source_aliases:
        derived_join = derived_join_by_alias.get(hdw_alias.upper())
        if derived_join:
            source_select = build_projected_derived_dws_join_select(
                derived_join.get('select_sql', ''),
                extract_logic,
                datafactory_source_map=datafactory_source_map,
                force_refresh_datafactory_dependencies=force_refresh_datafactory_dependencies,
                refresh_context=refresh_context,
            )
            if not source_select:
                source_select = build_derived_hdw_source_select_via_projection_cte(
                    derived_join.get('select_sql', ''),
                    extract_logic,
                    datafactory_source_map=datafactory_source_map,
                    force_refresh_datafactory_dependencies=force_refresh_datafactory_dependencies,
                    refresh_context=refresh_context,
                )
            if not source_select:
                source_select = build_projection_source_select_for_derived_join_required_fields(
                    derived_join.get('select_sql', ''),
                    required_fields_by_alias.get(hdw_alias, []),
                    extract_logic,
                    datafactory_source_map=datafactory_source_map,
                    force_refresh_datafactory_dependencies=force_refresh_datafactory_dependencies,
                    refresh_context=refresh_context,
                )
        else:
            source_info = resolve_hdw_alias_projection_source(
                hdw_alias,
                alias_to_table,
                hdw_main_table,
                hdw_source_sql,
                extract_logic,
                datafactory_source_map=datafactory_source_map,
                force_refresh_datafactory_dependencies=force_refresh_datafactory_dependencies,
                refresh_context=refresh_context,
            )
            source_sql = source_info.get('source_sql', '')
            source_target_table = source_info.get('source_target_table', '')
            if not source_sql or not source_target_table:
                return ''
            source_required_fields = required_fields_by_alias.get(hdw_alias, [])
            if hdw_alias == top_derived_main_alias and top_derived_main_select:
                source_required_fields = top_derived_main_source_required_fields(
                    top_derived_main_select,
                    source_required_fields,
                )
            source_select = build_projection_source_select_for_hdw_table(
                source_sql,
                source_target_table,
                required_fields=source_required_fields,
                datafactory_source_map=datafactory_source_map,
                force_refresh_datafactory_dependencies=force_refresh_datafactory_dependencies,
                refresh_context=refresh_context,
            )
        if not source_select or not extract_schema_aware_ods_table_refs(source_select):
            return ''

        cte_defs, final_select = split_cte_prefixed_select(source_select)
        if not final_select:
            return ''
        support_cte_defs.extend(cte_defs)
        source_cte = f"{hdw_alias}_ODS_SRC"
        alias_to_source_cte[hdw_alias] = source_cte
        final_selects_by_alias[hdw_alias] = final_select
        if hdw_alias == top_derived_main_alias and top_derived_main_select:
            raw_source_cte = f"{hdw_alias}_HDW_SRC"
            projected_main_select = project_top_derived_main_select(
                top_derived_main_select,
                raw_source_cte,
                required_fields_by_alias.get(hdw_alias, []),
            )
            if not projected_main_select:
                return ''
            source_cte_defs.append(f"{raw_source_cte} AS (\n{final_select}\n)")
            source_cte_defs.append(f"{source_cte} AS (\n{projected_main_select}\n)")
        else:
            source_cte_defs.append(f"{source_cte} AS (\n{final_select}\n)")

    projected_metric = replace_hdw_alias_refs_with_source_ctes(hdw_measure_expression, alias_to_source_cte)
    projected_metric = simplify_redundant_expression_parentheses(projected_metric)
    if projected_expression_has_unresolved_hdw_aliases(projected_metric, source_aliases):
        return ''

    source_cte_qualifiers = set(alias_to_source_cte.values())
    main_source_cte = alias_to_source_cte.get(main_alias)
    if not main_source_cte:
        return ''
    tail_lines = [f"FROM {main_source_cte} {main_source_cte}"]
    joined_aliases = {main_alias}
    span = find_select_clause_span(hdw_select_sql)
    if not span:
        return ''

    for start, end in iter_top_level_join_spans(hdw_select_sql, span[1]):
        join_sql = hdw_select_sql[start:end]
        join_alias = parse_top_level_join_alias(join_sql)
        if join_alias not in alias_to_source_cte or join_alias == main_alias:
            continue
        on_start = find_top_level_keyword(join_sql, 0, (r'\bON\b',))
        if on_start == -1:
            return ''
        join_conditions = [
            normalize_source_cte_join_condition_types(
                replace_hdw_alias_refs_with_source_ctes(condition.strip(), alias_to_source_cte),
                source_cte_qualifiers,
            )
            for condition in split_top_level_and_conditions(join_sql[on_start + len('ON'):])
            if condition.strip()
        ]
        if not join_conditions:
            return ''
        if any(projected_expression_has_unresolved_hdw_aliases(condition, source_aliases) for condition in join_conditions):
            return ''
        if any(set(extract_expression_qualifiers(condition)) - source_cte_qualifiers for condition in join_conditions):
            return ''
        join_type = extract_join_type_from_join_sql(join_sql)
        join_source_cte = alias_to_source_cte[join_alias]
        tail_lines.append(f"{join_type} {join_source_cte} {join_source_cte}")
        tail_lines.append("  ON " + join_conditions[0])
        for condition in join_conditions[1:]:
            tail_lines.append(" AND " + condition)
        joined_aliases.add(join_alias)

    missing_join_aliases = set(source_aliases) - joined_aliases
    if missing_join_aliases:
        return ''

    projected_where_conditions = []
    seen_where = set()
    for raw_condition in extract_top_level_where_conditions_from_select(hdw_select_sql):
        if contains_increment_filter_condition(raw_condition):
            continue
        if contains_query_scope_filter_condition(raw_condition):
            continue
        projected_condition = replace_hdw_alias_refs_with_source_ctes(raw_condition, alias_to_source_cte)
        projected_condition = simplify_redundant_expression_parentheses(projected_condition)
        if projected_expression_has_unresolved_hdw_aliases(projected_condition, source_aliases):
            return ''
        if set(extract_expression_qualifiers(projected_condition)) - source_cte_qualifiers:
            return ''
        key = normalize_filter_condition_for_compare(projected_condition)
        if key in seen_where:
            continue
        seen_where.add(key)
        projected_where_conditions.append(projected_condition)

    if projected_where_conditions:
        tail_lines.append("WHERE " + projected_where_conditions[0])
        for condition in projected_where_conditions[1:]:
            tail_lines.append("  AND " + condition)

    cte_parts = support_cte_defs + source_cte_defs
    if not cte_parts:
        return ''
    query_tail = normalize_datafactory_cte_join_comparisons("\n".join(tail_lines))
    query = (
        "WITH " + ",\n".join(cte_parts) + "\n"
        f"SELECT {strip_balanced_outer_parentheses(projected_metric)} ODS_VALUE\n"
        f"{query_tail};"
    )
    return normalize_sql_identifier_quotes(strip_empty_where_boolean_groups(query))


def render_exists_query_from_source_select(source_select_sql):
    """把 source SELECT 渲染成可嵌入 EXISTS 的 SELECT 1 查询。"""
    exists_query = render_metric_sql_from_source_select(
        source_select_sql,
        '1',
        'EXISTS_VALUE',
        strip_grouping=True,
        strip_query_scope_filters=True,
    )
    if not exists_query:
        return ''
    exists_query = re.sub(
        r'(?is)^\s*SELECT\s+1\s+EXISTS_VALUE\b',
        'SELECT 1',
        exists_query.strip(),
        count=1,
    )
    return strip_sql_statement_semicolon(exists_query)


def build_correlated_exists_filter_for_missing_source(
    layer_sql,
    raw_condition,
    upstream_table,
    upstream_source_sql,
    upstream_alias,
    missing_source,
):
    """为上一层 JOIN 表过滤构造 ODS correlated EXISTS 条件。"""
    source_alias = missing_source.get('source_alias', '')
    source_table = missing_source.get('source_table', '')
    source_sql = missing_source.get('source_sql', '')
    if not source_alias or not source_table or not source_sql:
        return ''

    projected_filter = project_expression_through_extract_sql(
        raw_condition,
        source_table,
        source_sql,
        upstream_alias=source_alias,
    )
    projected_filter = simplify_metric_case_conditions(projected_filter)
    projected_filter = simplify_redundant_expression_parentheses(projected_filter)
    if expression_has_qualifier(projected_filter, source_alias) or expression_has_qualifier(projected_filter, source_table):
        return ''

    source_select = (
        find_direct_source_select_for_projected_expression(source_sql, source_table, projected_filter)
        or find_source_select_for_projected_expression(
            source_sql,
            source_table,
            projected_filter,
            allow_temp_source_inlining=True,
        )
    )
    exists_query = render_exists_query_from_source_select(source_select)
    if not exists_query:
        return ''

    projection_sources = [
        {
            'source_table': upstream_table,
            'source_alias': upstream_alias,
            'source_sql': upstream_source_sql,
        },
        {
            'source_table': source_table,
            'source_alias': source_alias,
            'source_sql': source_sql,
        },
    ]
    projected_join_conditions = []
    for join_alias in ordered_unique_upper([source_alias, upstream_alias]):
        for join_condition in extract_join_on_conditions_for_alias(layer_sql, join_alias):
            projected_join = project_expression_through_multiple_extract_sql(join_condition, projection_sources)
            unresolved = [
                qualifier
                for qualifier in (upstream_alias, upstream_table, source_alias, source_table)
                if expression_has_qualifier(projected_join, qualifier)
            ]
            if unresolved or is_self_equality_condition(projected_join):
                continue
            projected_join_conditions.append(projected_join)

    if not projected_join_conditions:
        return ''

    for projected_join in projected_join_conditions:
        exists_query = append_sql_filter_condition(exists_query, projected_join)
    exists_query = append_sql_filter_condition(exists_query, projected_filter)
    inner_sql = '\n'.join(f"    {line}" for line in strip_sql_statement_semicolon(exists_query).splitlines())
    return f"EXISTS (\n{inner_sql}\n  )"


def find_ods_tables_for_hdw_table(hdw_table, extract_logic, datafactory_ods_map=None):
    """根据单个 HDW 表抽取逻辑识别其 ODS/DWD 表。"""
    if not hdw_table:
        return []
    hdw_mapping = extract_logic.get(hdw_table.upper(), {})
    hdw_source_sql = hdw_mapping.get('source_sql', '')
    ods_tables = ordered_unique_upper(
        extract_ods_tables_from_source_sql(
            hdw_source_sql,
            extract_logic=extract_logic,
            hdw_table=hdw_table,
        )
    )
    if ods_tables:
        return ods_tables

    datafactory_ods_map = datafactory_ods_map or {}
    fallback_tables = ordered_unique_upper(datafactory_ods_map.get(hdw_table.upper(), []))
    if fallback_tables:
        return fallback_tables
    return []


def resolve_ods_dependency_for_hdw_table(hdw_table, extract_logic, datafactory_source_map=None):
    """解析单个 HDW 表的 ODS 依赖；缺少来源 SQL 时返回可写入输出的原因。"""
    if not hdw_table:
        return [], ''

    hdw_table_upper = hdw_table.upper()
    hdw_mapping = extract_logic.get(hdw_table_upper, {})
    hdw_source_sql = hdw_mapping.get('source_sql', '')
    if hdw_source_sql:
        return ordered_unique_upper(
            extract_ods_tables_from_source_sql(
                hdw_source_sql,
                extract_logic=extract_logic,
                hdw_table=hdw_table,
            )
        ), ''

    datafactory_source_map = datafactory_source_map or {}
    latest_source_sql = ''
    for candidate in datafactory_hdw_source_table_candidates(hdw_table_upper):
        latest_source_sql = datafactory_source_map.get(candidate, '')
        if latest_source_sql:
            break
    if latest_source_sql:
        ods_tables = ordered_unique_upper(
            extract_ods_tables_from_source_sql(
                latest_source_sql,
                extract_logic=extract_logic,
                hdw_table=hdw_table,
            )
        )
        if ods_tables:
            return ods_tables, ''
        return [], f"{hdw_table_upper}: 内置 DataFactory SQL 提取器最新SQL未解析出 ODS 表"

    return [], (
        f"{hdw_table_upper}: 当前 extract_logic 无 source_sql，且 "
        "内置 DataFactory SQL 提取器最新SQL未找到"
        f"{datafactory_old_refresh_failure_message()}"
    )


def normalize_excel_cell(value):
    """把 Excel 单元格值规范成字符串。"""
    try:
        import pandas as pd
        if pd.isna(value):
            return ''
    except Exception:
        pass
    text = str(value).strip()
    return '' if text.lower() in {'nan', 'none', 'null'} else text


def normalize_supplement_flag(value):
    """把补录标识规范成“是/否/空”。"""
    text = normalize_excel_cell(value).lower()
    if text in {'1', 'true', 't', 'yes', 'y', '是', '补录'}:
        return '是'
    if text in {'0', 'false', 'f', 'no', 'n', '否', '非补录'}:
        return '否'
    return ''


def is_supplement_value(value):
    return normalize_supplement_flag(value) == '是'


QUALITY_VERSION_ENV = "METRICS_QUALITY_VERSION"
DEFAULT_QUALITY_VERSION = "V2612"


def current_quality_version():
    return os.environ.get(QUALITY_VERSION_ENV, "").strip().upper() or DEFAULT_QUALITY_VERSION


def quality_version_supports_app_indicator_type(version=None):
    """2612 及以后版本的指标类型以 app_indicator.indicator_type 为准。"""
    text = (version or current_quality_version()).upper()
    match = re.search(r"(\d{4})", text)
    if not match:
        return True
    return int(match.group(1)) >= 2612


def normalize_indicator_type(value):
    """规范指标类型：0=原子、1=派生、2=复合。"""
    text = normalize_excel_cell(value).lower()
    if text in {'0', '0.0', 'atomic', '原子', '原子指标'}:
        return '0'
    if text in {'1', '1.0', 'derived', 'derive', '衍生', '派生', '衍生指标', '派生指标'}:
        return '1'
    if text in {'2', '2.0', 'composite', '复合', '复合指标'}:
        return '2'
    return ''


INDICATOR_TYPE_LABELS = {
    '0': '原子指标',
    '1': '派生指标',
    '2': '复合指标',
}


def display_indicator_type(value):
    return INDICATOR_TYPE_LABELS.get(normalize_indicator_type(value), '')


def parse_indicator_ids_from_text(text):
    result = []
    seen = set()
    for match in INDICATOR_CODE_PATTERN.findall(str(text or '').upper()):
        if match not in seen:
            seen.add(match)
            result.append(match)
    return result


def indicator_dependency_text(indicator):
    for key_group in (
        ('depend_indicator',),
        ('depend_index_json',),
        ('cal_expression', 'measure_expression', 'formula'),
    ):
        parts = []
        for key in key_group:
            value = indicator.get(key, '')
            if value:
                parts.append(str(value))
        if parts:
            return '\n'.join(parts)
    return ''


def indicator_dependency_codes(indicator):
    return [code for code in parse_indicator_ids_from_text(indicator_dependency_text(indicator)) if '_' in code]


def first_existing_column(columns, candidates):
    for candidate in candidates:
        if candidate in columns:
            return candidate
    for column in columns:
        for candidate in candidates:
            if candidate in column:
                return column
    return ''


def load_atomic_indicators_from_excel(input_file, sheet_name='原子指标清单'):
    """读取当前工具生成/导入的原子指标 Excel。"""
    import pandas as pd

    df = pd.read_excel(input_file, sheet_name=sheet_name, dtype=str).fillna('')
    df.columns = [str(col).strip() for col in df.columns]

    code_col = first_existing_column(df.columns, ['指标id（caliber_code）', 'caliber_code', '指标id'])
    name_col = first_existing_column(df.columns, ['指标名称（caliber_name）', 'caliber_name', '指标名称'])
    supplement_col = first_existing_column(df.columns, ['是否补录类', '是否补录', 'is_supplement'])
    indicator_type_col = first_existing_column(df.columns, ['指标类型(indicator_type)', 'indicator_type', '指标类型'])
    sql_col = first_existing_column(df.columns, ['指标计算sql（sql_middle）', 'sql_middle', '计算sql'])

    if not code_col:
        raise ValueError('原子指标 Excel 缺少指标id（caliber_code）列')

    indicators = []
    seen = set()
    for _, row in df.iterrows():
        caliber_code = normalize_excel_cell(row.get(code_col))
        if not caliber_code or caliber_code in seen:
            continue
        seen.add(caliber_code)
        indicators.append({
            'caliber_code': caliber_code,
            'indicator_name': normalize_excel_cell(row.get(name_col)) if name_col else '',
            '是否补录类': normalize_supplement_flag(row.get(supplement_col)) if supplement_col else '',
            'is_supplement': is_supplement_value(row.get(supplement_col)) if supplement_col else False,
            'indicator_type': normalize_indicator_type(row.get(indicator_type_col)) if indicator_type_col else '',
            'sql_middle': normalize_excel_cell(row.get(sql_col)) if sql_col else '',
        })
    return indicators


def normalize_requested_caliber_codes(value):
    """归一化当前页/子集批量生成传入的指标代码列表。"""
    if isinstance(value, str):
        raw_codes = [item.strip() for item in re.split(r'[,，;\n\r]+', value)]
    elif isinstance(value, (list, tuple, set)):
        raw_codes = [str(item or '').strip() for item in value]
    else:
        raw_codes = []
    codes = []
    seen = set()
    for code in raw_codes:
        if not code or code in seen:
            continue
        seen.add(code)
        codes.append(code)
    return codes


def filter_atomic_indicators_by_requested_codes(indicators, requested_codes):
    """按当前页请求的指标代码过滤原子指标，并保持请求顺序。"""
    codes = normalize_requested_caliber_codes(requested_codes)
    if not codes:
        return list(indicators or [])
    by_code = {
        str(indicator.get('caliber_code', '')).strip().upper(): indicator
        for indicator in indicators or []
        if str(indicator.get('caliber_code', '')).strip()
    }
    filtered = []
    for code in codes:
        indicator = by_code.get(code.upper())
        if indicator:
            filtered.append(indicator)
    return filtered


def sanitize_output_folder_name(value):
    """将画布名称转换为可用于目录名的稳定文本。"""
    return normalize_canvas_output_dir_name(value)


def normalize_canvas_output_dir_name(value):
    """将画布名称转换为最终交付目录名。"""
    text = normalize_excel_cell(value)
    text = re.sub(r'（\s*(\d{4})\s*年版\s*）', r'_\1版', text)
    text = re.sub(r'\(\s*(\d{4})\s*年版\s*\)', r'_\1版', text)
    text = re.sub(r'[（）()]', '_', text)
    text = re.sub(r'[\\/:*?"<>|\s]+', '_', text).strip('_')
    text = re.sub(r'_+', '_', text).strip('_')
    text = text.replace('_-', '-').replace('-_', '-')
    return text or '未命名画布'


def ordered_append(target, value):
    if value and value not in target:
        target.append(value)


def find_canvas_summary_file(input_file):
    """查找 canvas-indicators 同目录生成的菜单画布指标汇总工作簿。"""
    input_path = os.path.abspath(str(input_file))
    input_dir = os.path.dirname(input_path)
    if not input_dir:
        return ''
    candidates = sorted(
        os.path.join(input_dir, name)
        for name in os.listdir(input_dir)
        if name.endswith('菜单画布指标汇总.xlsx')
    )
    return candidates[0] if candidates else ''


def find_canvas_atomic_dependency_summary_file(input_file):
    """查找同目录已生成的画布原子指标依赖汇总工作簿。"""
    input_path = os.path.abspath(str(input_file))
    input_dir = os.path.dirname(input_path)
    if not input_dir:
        return ''
    candidates = sorted(
        os.path.join(input_dir, name)
        for name in os.listdir(input_dir)
        if name.endswith('画布原子指标依赖汇总.xlsx')
    )
    return candidates[0] if candidates else ''


def split_multivalue_cell(value):
    """拆分 Excel 单元格中的多值字段，兼容换行和逗号。"""
    text = normalize_excel_cell(value)
    if not text:
        return []
    return [part.strip() for part in re.split(r'[\n,，;；]+', text) if part.strip()]


def load_canvas_atomic_dependency_summary_rows(input_file):
    """读取已展开的画布原子指标依赖汇总。"""
    import pandas as pd

    summary_file = find_canvas_atomic_dependency_summary_file(input_file)
    if not summary_file:
        return [], ''
    try:
        df = pd.read_excel(summary_file, sheet_name='画布原子指标依赖', dtype=str).fillna('')
    except Exception:
        return [], summary_file
    df.columns = [str(col).strip() for col in df.columns]
    return df.to_dict(orient='records'), summary_file


def match_canvas_key_for_dependency_row(row, canvases):
    row_canvas_id = normalize_excel_cell(row.get('画布ID'))
    row_screen_id = normalize_excel_cell(row.get('screen_id'))
    row_canvas_name = normalize_excel_cell(row.get('画布名称'))
    row_folder_name = normalize_canvas_output_dir_name(row_canvas_name) if row_canvas_name else ''

    for key, canvas in canvases.items():
        if row_canvas_id and row_canvas_id == normalize_excel_cell(canvas.get('canvas_id')):
            return key
        if row_screen_id and row_screen_id == normalize_excel_cell(canvas.get('screen_id')):
            return key
        if row_canvas_name and row_canvas_name == normalize_excel_cell(canvas.get('display_name')):
            return key
        if row_folder_name and row_folder_name == normalize_excel_cell(canvas.get('folder_name')):
            return key
    return ''


def apply_canvas_atomic_dependency_summary(canvas_context, input_file):
    """用已展开的画布原子指标依赖汇总覆盖旧展开明细。"""
    rows, summary_file = load_canvas_atomic_dependency_summary_rows(input_file)
    if not rows:
        return False

    canvases = canvas_context.get('canvases') or {}
    rows_by_canvas = defaultdict(list)
    for row in rows:
        canvas_key = match_canvas_key_for_dependency_row(row, canvases)
        if canvas_key:
            rows_by_canvas[canvas_key].append(row)
    if not rows_by_canvas:
        return False

    memberships = defaultdict(list)
    atomic_definitions = {}
    ordered_atomic_codes = []

    for canvas_key, canvas in canvases.items():
        canvas_rows = rows_by_canvas.get(canvas_key)
        if not canvas_rows:
            for code in unique_canvas_atomic_codes(canvas):
                ordered_append(memberships[code], canvas_key)
            continue

        canvas['atomic_links'] = []
        link_keys = set()
        for source_entry in canvas.get('config_indicators', {}).values():
            source_entry['atomic_codes'] = []

        for row in canvas_rows:
            atomic_code = normalize_excel_cell(row.get('原子指标代码'))
            if not atomic_code:
                continue
            atomic_name = normalize_excel_cell(row.get('原子指标名称'))
            atomic_supplement = normalize_supplement_flag(row.get('是否补录类'))
            atomic_type = normalize_indicator_type(row.get('指标类型'))
            atomic_definitions[atomic_code] = {
                'caliber_code': atomic_code,
                'indicator_name': atomic_name,
                '是否补录类': atomic_supplement,
                'is_supplement': atomic_supplement == '是',
                'indicator_type': atomic_type,
                'fact_table': normalize_excel_cell(row.get('事实表')),
                'fact_measure': normalize_excel_cell(row.get('度量值')),
            }
            ordered_append(ordered_atomic_codes, atomic_code)
            ordered_append(memberships[atomic_code], canvas_key)

            source_codes = split_multivalue_cell(row.get('关联画布配置指标代码'))
            source_names = split_multivalue_cell(row.get('关联画布配置指标名称'))
            if not source_codes:
                source_codes = [atomic_code]
            for index, source_code in enumerate(source_codes):
                source_name = source_names[index] if index < len(source_names) else ''
                source_entry = canvas['config_indicators'].setdefault(source_code, {
                    'code': source_code,
                    'name': source_name,
                    '是否补录类': '',
                    'indicator_type': '',
                    'formula': '',
                    'atomic_codes': [],
                })
                if source_name and not source_entry.get('name'):
                    source_entry['name'] = source_name
                ordered_append(source_entry['atomic_codes'], atomic_code)
                link_key = (source_code, atomic_code)
                if link_key in link_keys:
                    continue
                link_keys.add(link_key)
                canvas['atomic_links'].append({
                    'source_code': source_code,
                    'source_name': source_entry.get('name') or source_name,
                    'atomic_code': atomic_code,
                    'atomic_name': atomic_name,
                    'atomic_supplement': atomic_supplement,
                    'atomic_sql_middle': '',
                })

    if not ordered_atomic_codes:
        return False
    canvas_context['memberships'] = dict(memberships)
    canvas_context['atomic_definitions'] = atomic_definitions
    canvas_context['ordered_atomic_codes'] = ordered_atomic_codes
    canvas_context['atomic_dependency_summary_file'] = summary_file
    canvas_context['dependency_summary_applied'] = True
    return True


def canvas_context_atomic_indicators(canvas_context):
    indicators = []
    for atomic_code in canvas_context.get('ordered_atomic_codes') or []:
        indicator = (canvas_context.get('atomic_definitions') or {}).get(atomic_code, {})
        indicators.append({
            'caliber_code': atomic_code,
            'indicator_name': indicator.get('indicator_name', ''),
            '是否补录类': indicator.get('是否补录类', ''),
            'is_supplement': bool(indicator.get('is_supplement')),
            'indicator_type': normalize_indicator_type(indicator.get('indicator_type', '')),
            'sql_middle': indicator.get('sql_middle', ''),
        })
    return indicators


def load_canvas_indicator_definitions(input_file):
    """读取同目录“画布指标清单.xlsx”中的配置指标名称和公式。"""
    import pandas as pd

    input_dir = os.path.dirname(os.path.abspath(str(input_file)))
    definition_file = os.path.join(input_dir, '画布指标清单.xlsx')
    if not os.path.exists(definition_file):
        return {}
    try:
        df = pd.read_excel(definition_file, sheet_name='画布指标清单', dtype=str).fillna('')
    except Exception:
        return {}
    df.columns = [str(col).strip() for col in df.columns]
    code_col = first_existing_column(df.columns, ['指标id（caliber_code）', '指标口径代码', 'caliber_code'])
    name_col = first_existing_column(df.columns, ['指标名称（caliber_name）', '指标名称', 'caliber_name'])
    supplement_col = first_existing_column(df.columns, ['是否补录类', '是否补录', 'is_supplement'])
    indicator_type_col = first_existing_column(df.columns, ['指标类型(indicator_type)', 'indicator_type', '指标类型'])
    formula_col = first_existing_column(df.columns, ['指标计算公式(depend_indicator)', 'depend_indicator', '计算公式'])
    if not code_col:
        return {}
    definitions = {}
    for _, row in df.iterrows():
        code = normalize_excel_cell(row.get(code_col))
        if not code:
            continue
        definitions[code] = {
            'code': code,
            'name': normalize_excel_cell(row.get(name_col)) if name_col else '',
            '是否补录类': normalize_supplement_flag(row.get(supplement_col)) if supplement_col else '',
            'indicator_type': normalize_indicator_type(row.get(indicator_type_col)) if indicator_type_col else '',
            'formula': normalize_excel_cell(row.get(formula_col)) if formula_col else '',
        }
    return definitions


def load_atomic_indicator_definition_map(input_file):
    """读取原子指标清单，便于画布交付包补齐名称和补录标记。"""
    definitions = {}
    for indicator in load_atomic_indicators_from_excel(input_file):
        code = indicator.get('caliber_code', '')
        if code:
            definitions[code] = indicator
    return definitions


def make_unique_canvas_key(canvases, folder_name, canvas_id='', screen_id=''):
    """按画布目录名生成稳定 key；同名不同画布时追加 ID。"""
    base_key = folder_name or '未命名画布'
    existing = canvases.get(base_key)
    if not existing:
        return base_key
    if (
        existing.get('canvas_id') == canvas_id
        and existing.get('screen_id') == screen_id
    ):
        return base_key
    suffix = screen_id or canvas_id
    if suffix:
        candidate = f"{base_key}_{suffix}"
        if candidate not in canvases:
            return candidate
    index = 2
    while f"{base_key}_{index}" in canvases:
        index += 1
    return f"{base_key}_{index}"


def load_canvas_delivery_context(input_file):
    """读取画布级交付需要的上下文；非 canvas-indicators 产物返回 None。"""
    import pandas as pd

    summary_file = find_canvas_summary_file(input_file)
    if not summary_file:
        return None

    try:
        menu_df = pd.read_excel(summary_file, sheet_name='菜单画布指标明细', dtype=str).fillna('')
        detail_df = pd.read_excel(input_file, sheet_name='展开明细', dtype=str).fillna('')
    except Exception:
        return None

    menu_df.columns = [str(col).strip() for col in menu_df.columns]
    detail_df.columns = [str(col).strip() for col in detail_df.columns]
    menu_indicator_col = first_existing_column(menu_df.columns, ['指标口径代码', '指标id（caliber_code）', 'caliber_code'])
    canvas_name_col = first_existing_column(menu_df.columns, ['画布名称', 'screen_name'])
    canvas_id_col = first_existing_column(menu_df.columns, ['画布ID', 'canvas_id', '报表ID'])
    screen_id_col = first_existing_column(menu_df.columns, ['screen_id', 'screenId'])
    source_col = first_existing_column(detail_df.columns, ['来源指标id（caliber_code）', '来源指标代码', 'source_indicator_code'])
    atomic_col = first_existing_column(detail_df.columns, ['原子指标id（caliber_code）', '原子指标代码', 'atomic_code'])
    atomic_name_col = first_existing_column(detail_df.columns, ['原子指标名称（caliber_name）', '原子指标名称', 'atomic_name'])
    atomic_supplement_col = first_existing_column(detail_df.columns, ['原子指标是否补录类', '是否补录类', '是否补录'])
    atomic_sql_col = first_existing_column(detail_df.columns, ['原子指标计算sql（sql_middle）', 'sql_middle', '计算sql'])
    status_col = first_existing_column(detail_df.columns, ['状态', 'status'])
    if not menu_indicator_col or not canvas_name_col or not source_col or not atomic_col:
        return None

    source_definitions = load_canvas_indicator_definitions(input_file)
    atomic_definitions = load_atomic_indicator_definition_map(input_file)
    canvases = {}
    source_to_canvas_keys = defaultdict(list)

    for _, row in menu_df.iterrows():
        source_code = normalize_excel_cell(row.get(menu_indicator_col))
        canvas_name = normalize_excel_cell(row.get(canvas_name_col)) or '未命名画布'
        canvas_id = normalize_excel_cell(row.get(canvas_id_col)) if canvas_id_col else ''
        screen_id = normalize_excel_cell(row.get(screen_id_col)) if screen_id_col else ''
        if not source_code:
            continue

        folder_name = normalize_canvas_output_dir_name(canvas_name)
        key = make_unique_canvas_key(canvases, folder_name, canvas_id=canvas_id, screen_id=screen_id)
        if key not in canvases:
            canvases[key] = {
                'key': key,
                'display_name': canvas_name,
                'folder_name': key,
                'canvas_id': canvas_id,
                'screen_id': screen_id,
                'config_indicators': {},
                'atomic_links': [],
                '_link_keys': set(),
            }
        source_definition = source_definitions.get(source_code, {})
        canvases[key]['config_indicators'].setdefault(source_code, {
            'code': source_code,
            'name': source_definition.get('name', ''),
            '是否补录类': source_definition.get('是否补录类', ''),
            'indicator_type': source_definition.get('indicator_type', ''),
            'formula': source_definition.get('formula', ''),
            'atomic_codes': [],
        })
        ordered_append(source_to_canvas_keys[source_code], key)

    if not canvases:
        return None

    memberships = defaultdict(list)
    source_to_atomic_rows = defaultdict(list)
    for _, row in detail_df.iterrows():
        status = normalize_excel_cell(row.get(status_col)) if status_col else ''
        if status and status != '原子指标':
            continue
        source_code = normalize_excel_cell(row.get(source_col))
        atomic_code = normalize_excel_cell(row.get(atomic_col))
        if not source_code or not atomic_code:
            continue
        atomic_definition = atomic_definitions.get(atomic_code, {})
        source_to_atomic_rows[source_code].append({
            'source_code': source_code,
            'atomic_code': atomic_code,
            'atomic_name': normalize_excel_cell(row.get(atomic_name_col)) if atomic_name_col else atomic_definition.get('indicator_name', ''),
            'atomic_supplement': normalize_supplement_flag(row.get(atomic_supplement_col)) if atomic_supplement_col else atomic_definition.get('是否补录类', ''),
            'atomic_sql_middle': normalize_excel_cell(row.get(atomic_sql_col)) if atomic_sql_col else atomic_definition.get('sql_middle', ''),
        })

    for source_code, canvas_keys in source_to_canvas_keys.items():
        rows = source_to_atomic_rows.get(source_code) or [{
            'source_code': source_code,
            'atomic_code': source_code,
            'atomic_name': source_definitions.get(source_code, {}).get('name', ''),
            'atomic_supplement': atomic_definitions.get(source_code, {}).get('是否补录类', ''),
            'atomic_sql_middle': atomic_definitions.get(source_code, {}).get('sql_middle', ''),
        }]
        for canvas_key in canvas_keys:
            canvas = canvases[canvas_key]
            source_definition = source_definitions.get(source_code, {})
            source_entry = canvas['config_indicators'].setdefault(source_code, {
                'code': source_code,
                'name': source_definition.get('name', ''),
                '是否补录类': source_definition.get('是否补录类', ''),
                'indicator_type': source_definition.get('indicator_type', ''),
                'formula': source_definition.get('formula', ''),
                'atomic_codes': [],
            })
            for atomic_row in rows:
                atomic_code = atomic_row.get('atomic_code', '')
                if not atomic_code:
                    continue
                ordered_append(source_entry['atomic_codes'], atomic_code)
                ordered_append(memberships[atomic_code], canvas_key)
                link_key = (source_code, atomic_code)
                if link_key in canvas['_link_keys']:
                    continue
                canvas['_link_keys'].add(link_key)
                source_name = source_entry.get('name') or atomic_row.get('atomic_name', '')
                canvas['atomic_links'].append({
                    'source_code': source_code,
                    'source_name': source_name,
                    'atomic_code': atomic_code,
                    'atomic_name': atomic_row.get('atomic_name', ''),
                    'atomic_supplement': atomic_row.get('atomic_supplement', ''),
                    'atomic_sql_middle': atomic_row.get('atomic_sql_middle', ''),
                })

    for canvas in canvases.values():
        canvas.pop('_link_keys', None)

    delivery_root = os.path.dirname(os.path.abspath(os.path.dirname(str(input_file))))
    context = {
        'summary_file': summary_file,
        'input_file': os.path.abspath(str(input_file)),
        'delivery_root': delivery_root,
        'canvases': canvases,
        'memberships': dict(memberships),
        'source_definitions': source_definitions,
        'atomic_definitions': atomic_definitions,
    }
    apply_canvas_atomic_dependency_summary(context, input_file)
    return context


def first_indicator_match(matches):
    if isinstance(matches, list):
        return matches[0] if matches else None
    if isinstance(matches, dict):
        return matches
    return None


def collect_canvas_source_codes(canvas_context):
    codes = []
    for canvas in (canvas_context or {}).get('canvases', {}).values():
        for source_code in canvas.get('config_indicators', {}):
            ordered_append(codes, source_code)
    return codes


def use_indicator_caliber_definition_api(db_config):
    """生产生成入口用 getIndicatorCaliberDefinition 的 indicatorCaliberType 判定类型。"""
    config = db_config or {}
    source = normalize_excel_cell(config.get('indicator_definition_source')).strip().lower()
    if source in {'', 'db', 'database', 'execute_query', 'sql'}:
        return False
    if source in {'auto', 'api', 'getindicatorcaliberdefinition'}:
        return True
    explicit = config.get('use_indicator_caliber_definition_api')
    if explicit is not None:
        return bool(explicit)
    return bool(config.get('indicator_definition_config') or config.get('app_indicator_config'))


def get_api_detail_value(raw_detail, *keys):
    if not isinstance(raw_detail, dict):
        return ''
    value = indicator_definition_fetcher.get_first_from_detail(raw_detail, *keys)
    return normalize_excel_cell(value)


def indicator_definition_summary_to_indicator(summary, requested_code):
    """把 getIndicatorCaliberDefinition 返回摘要转换为四端生成器内部结构。"""
    summary = summary or {}
    raw_detail = summary.get('raw') if isinstance(summary.get('raw'), dict) else {}
    supplement_label = normalize_supplement_flag(summary.get('supplementLabel'))
    if not supplement_label:
        if summary.get('isSupplement') is True:
            supplement_label = '是'
        elif summary.get('isSupplement') is False:
            supplement_label = '否'
        else:
            supplement_label = normalize_supplement_flag(
                get_api_detail_value(
                    raw_detail,
                    'isSupplement',
                    'is_supplement',
                    'supplement',
                    'supplementFlag',
                    'isSupplementRule',
                )
            )
    formula = normalize_excel_cell(summary.get('formula')) or get_api_detail_value(
        raw_detail,
        'dependIndicator',
        'depend_indicator',
        'dependIndex',
        'calExpression',
        'cal_expression',
        'measureExpression',
        'measure_expression',
        'formula',
        'calculationFormula',
    )
    return {
        'caliber_code': normalize_excel_cell(summary.get('caliberCode')) or normalize_excel_cell(requested_code),
        'indicator_id': normalize_excel_cell(summary.get('indicatorId')) or normalize_excel_cell(requested_code).split('_')[0],
        'indicator_name': normalize_excel_cell(summary.get('caliberName') or summary.get('indicatorName')),
        'fact_table': get_api_detail_value(raw_detail, 'factTable', 'fact_table'),
        'sql_middle': normalize_excel_cell(summary.get('calculationSql')) or get_api_detail_value(
            raw_detail,
            'sqlMiddle',
            'sql_middle',
            'currentPeriodSql',
            'current_period_sql',
        ),
        'current_period_sql': get_api_detail_value(raw_detail, 'currentPeriodSql', 'current_period_sql'),
        'cal_expression': get_api_detail_value(raw_detail, 'calExpression', 'cal_expression'),
        'measure_expression': get_api_detail_value(raw_detail, 'measureExpression', 'measure_expression'),
        'calculation_type': get_api_detail_value(raw_detail, 'calculationType', 'calculation_type'),
        'is_supplement': supplement_label == '是',
        '是否补录类': supplement_label,
        'fact_measure': get_api_detail_value(raw_detail, 'factMeasure', 'fact_measure'),
        'config_mode': get_api_detail_value(raw_detail, 'configMode', 'config_mode', 'type'),
        'indicator_type': normalize_indicator_type(summary.get('indicatorTypeCode')),
        'indicator_type_source': 'getIndicatorCaliberDefinition.indicatorCaliberType',
        'depend_indicator': formula,
        'depend_index_json': get_api_detail_value(raw_detail, 'dependIndexJson', 'depend_index_json'),
    }


def indicator_definition_error_to_indicator(caliber_code, error):
    """接口未能返回 indicatorCaliberType 时保留哨兵，避免回退误判为原子。"""
    code = normalize_excel_cell(caliber_code)
    return {
        'caliber_code': code,
        'indicator_id': code.split('_')[0] if code else '',
        'indicator_name': '',
        'fact_table': '',
        'sql_middle': '',
        'current_period_sql': '',
        'cal_expression': '',
        'measure_expression': '',
        'calculation_type': '',
        'is_supplement': False,
        '是否补录类': '',
        'fact_measure': '',
        'config_mode': '',
        'indicator_type': '',
        'indicator_type_source': 'getIndicatorCaliberDefinition.indicatorCaliberType',
        'indicator_definition_error': normalize_excel_cell(error),
        'depend_indicator': '',
        'depend_index_json': '',
    }


def mark_indicator_definition_database_fallback(indicator, requested_code, api_error):
    """标记 getIndicatorCaliberDefinition 失败后来自元数据库的备用定义。"""
    fallback = dict(indicator or {})
    code = normalize_excel_cell(fallback.get('caliber_code')) or normalize_excel_cell(requested_code)
    fallback['caliber_code'] = code
    if not fallback.get('indicator_id'):
        fallback['indicator_id'] = code.split('_')[0] if code else ''
    fallback['indicator_type'] = normalize_indicator_type(fallback.get('indicator_type', ''))
    fallback['indicator_type_source'] = (
        fallback.get('indicator_type_source')
        or 'odr60.app_indicator_caliber_define.indicator_caliber_type'
    )
    fallback['indicator_definition_source'] = 'database_fallback'
    fallback['indicator_definition_api_error'] = normalize_excel_cell(api_error)
    return fallback


def resolve_indicator_definition_api_inputs(db_config):
    config = db_config or {}
    return indicator_definition_fetcher.resolve_api_inputs(
        config_path=config.get('indicator_definition_config') or config.get('app_indicator_config') or APP_INDICATOR_CONFIG_PATH,
        base_url=config.get('indicator_definition_base_url'),
        token=config.get('indicator_definition_token'),
        detail_path=config.get('indicator_definition_detail_path'),
        preview_sql_path=config.get('indicator_definition_preview_sql_path'),
        timeout=config.get('indicator_definition_timeout'),
    )


def load_indicator_calibers_by_codes_from_api(caliber_codes, db_config):
    """按 getIndicatorCaliberDefinition 批量读取指标定义，类型只信 indicatorCaliberType。"""
    exact_codes = []
    for code in caliber_codes or []:
        code = normalize_excel_cell(code)
        if not code or code in exact_codes or '_' not in code:
            continue
        validate_caliber_code(code)
        exact_codes.append(code)
    if not exact_codes:
        return {}

    api_inputs = resolve_indicator_definition_api_inputs(db_config)
    result = defaultdict(list)
    total = len(exact_codes)
    for index, code in enumerate(exact_codes, 1):
        print(f"  [{index}/{total}] 通过 getIndicatorCaliberDefinition 判定指标类型：{code}", flush=True)
        try:
            summary = indicator_definition_fetcher.execute_with_retry(
                lambda current_code=code: indicator_definition_fetcher.fetch_indicator_definition(
                    current_code,
                    api_inputs,
                ),
                label=code,
            )
            indicator = indicator_definition_summary_to_indicator(summary, code)
        except Exception as exc:
            print(
                f"  ⚠️  {code} getIndicatorCaliberDefinition 未返回可用类型，尝试通过元数据库备用查询：{exc}",
                flush=True,
            )
            if not normalize_excel_cell((db_config or {}).get('metadata_db_config')):
                indicator = indicator_definition_error_to_indicator(code, exc)
                result[indicator['caliber_code'] or code].append(indicator)
                continue
            try:
                fallback_result = load_indicator_calibers_by_codes_from_db([code], db_config)
            except Exception as fallback_exc:
                print(
                    f"  ⚠️  {code} 元数据库备用查询失败，已标记为类型未知并跳过原子生成：{fallback_exc}",
                    flush=True,
                )
                indicator = indicator_definition_error_to_indicator(
                    code,
                    f"{exc}; database_fallback_error={fallback_exc}",
                )
            else:
                fallback_indicators = fallback_result.get(code) or []
                if fallback_indicators:
                    for fallback_indicator in fallback_indicators:
                        indicator = mark_indicator_definition_database_fallback(fallback_indicator, code, exc)
                        result[indicator['caliber_code'] or code].append(indicator)
                        if indicator['caliber_code'] != code:
                            result[code].append(indicator)
                    print(f"  ↳ {code} 已使用 odr60 指标定义表备用定义", flush=True)
                    continue
                print(
                    f"  ⚠️  {code} 元数据库备用查询未返回定义，已标记为类型未知并跳过原子生成",
                    flush=True,
                )
                indicator = indicator_definition_error_to_indicator(code, exc)
        result[indicator['caliber_code'] or code].append(indicator)
        if indicator['caliber_code'] != code:
            result[code].append(indicator)
    return dict(result)


def load_indicator_calibers_by_codes(caliber_codes, db_config):
    source = normalize_excel_cell((db_config or {}).get('indicator_definition_source')).strip().lower()
    if source == 'auto':
        if normalize_excel_cell((db_config or {}).get('metadata_db_config')):
            try:
                database_result = load_indicator_calibers_by_codes_from_db(caliber_codes, db_config)
                if database_result:
                    return database_result
            except Exception as exc:
                print(f"  ⚠️  ODR 指标定义查询不可用，自动改用运营决策 API：{exc}", flush=True)
        else:
            print("  ℹ️  ODR 未配置或已禁用，直接通过运营决策 API 查询指标定义", flush=True)
        return load_indicator_calibers_by_codes_from_api(caliber_codes, db_config)
    if use_indicator_caliber_definition_api(db_config):
        return load_indicator_calibers_by_codes_from_api(caliber_codes, db_config)
    return load_indicator_calibers_by_codes_from_db(caliber_codes, db_config)


def load_indicator_caliber_definition(caliber_code, db_config):
    source = normalize_excel_cell((db_config or {}).get('indicator_definition_source')).strip().lower()
    if source == 'auto':
        if normalize_excel_cell((db_config or {}).get('metadata_db_config')):
            try:
                database_result = load_indicator_caliber_from_db(caliber_code, db_config)
                if database_result:
                    return database_result
            except Exception as exc:
                print(f"  ⚠️  ODR 指标定义查询不可用，自动改用运营决策 API：{exc}", flush=True)
        else:
            print("  ℹ️  ODR 未配置或已禁用，直接通过运营决策 API 查询指标定义", flush=True)
        if '_' in normalize_excel_cell(caliber_code):
            return load_indicator_calibers_by_codes_from_api([caliber_code], db_config).get(caliber_code, [])
    if use_indicator_caliber_definition_api(db_config) and '_' in normalize_excel_cell(caliber_code):
        return load_indicator_calibers_by_codes_from_api([caliber_code], db_config).get(caliber_code, [])
    return load_indicator_caliber_from_db(caliber_code, db_config)


def load_indicator_type_dependency_definitions(source_codes, db_config):
    definitions = {}
    pending = list(source_codes or [])
    seen_requested = set()
    while pending:
        batch = []
        while pending and len(batch) < 80:
            code = pending.pop(0)
            if not code or code in seen_requested:
                continue
            seen_requested.add(code)
            batch.append(code)
        if not batch:
            continue
        fetched = load_indicator_calibers_by_codes(batch, db_config)
        for code, matches in fetched.items():
            indicator = first_indicator_match(matches)
            if not indicator:
                continue
            indicator['indicator_type'] = normalize_indicator_type(indicator.get('indicator_type', ''))
            definitions[code] = indicator
            child_codes = indicator_dependency_codes(indicator)
            # 2612+：1=派生指标直接生成四端脚本，不再向下展开；只有 2=复合指标展开。
            if indicator.get('indicator_type') == '2' or (not indicator.get('indicator_type') and child_codes):
                for child_code in child_codes:
                    if child_code not in definitions and child_code not in seen_requested and child_code not in pending:
                        pending.append(child_code)
    return definitions


def expand_indicator_type_dependencies(root_code, definitions, path=None):
    path = list(path or [])
    if root_code in path:
        return []
    indicator = definitions.get(root_code, {})
    indicator_type = normalize_indicator_type(indicator.get('indicator_type', ''))
    dependency_codes = indicator_dependency_codes(indicator)
    # 0=原子、1=派生：都有直接可生成的四端口径，作为叶子返回。
    if indicator_type in {'0', '1'}:
        return [root_code]
    # 2=复合：按依赖公式展开到原子/派生指标。
    if indicator_type == '2' or (not indicator_type and dependency_codes):
        atomic_codes = []
        for child_code in dependency_codes:
            for atomic_code in expand_indicator_type_dependencies(child_code, definitions, path + [root_code]):
                ordered_append(atomic_codes, atomic_code)
        return atomic_codes
    if indicator.get('indicator_type_source') and not indicator_type:
        return []
    return [root_code]


def rebuild_canvas_context_by_indicator_type(canvas_context, db_config):
    """用 indicator_type 重新展开画布配置指标，纠正旧展开明细误判。"""
    if not canvas_context:
        return canvas_context, None
    source_codes = collect_canvas_source_codes(canvas_context)
    definitions = load_indicator_type_dependency_definitions(source_codes, db_config)
    if not definitions:
        return canvas_context, None

    memberships = defaultdict(list)
    atomic_definitions = {}
    ordered_atomic_codes = []
    for canvas_key, canvas in canvas_context.get('canvases', {}).items():
        canvas['atomic_links'] = []
        link_keys = set()
        for source_code, source_entry in canvas.get('config_indicators', {}).items():
            source_indicator = definitions.get(source_code, {})
            if source_indicator:
                source_entry['name'] = source_entry.get('name') or source_indicator.get('indicator_name', '')
                source_entry['indicator_type'] = normalize_indicator_type(source_indicator.get('indicator_type', ''))
                if not source_entry['indicator_type'] and indicator_dependency_codes(source_indicator):
                    source_entry['indicator_type_missing_dependency_fallback'] = '是'
                source_entry['是否补录类'] = source_indicator.get('是否补录类', source_entry.get('是否补录类', ''))
                source_entry['formula'] = (
                    source_indicator.get('depend_indicator')
                    or source_indicator.get('cal_expression')
                    or source_entry.get('formula', '')
                )
            atomic_codes = expand_indicator_type_dependencies(source_code, definitions)
            source_entry['atomic_codes'] = []
            for atomic_code in atomic_codes:
                atomic_indicator = definitions.get(atomic_code, {})
                if normalize_indicator_type(atomic_indicator.get('indicator_type', '')) not in {'', '0', '1'}:
                    continue
                ordered_append(source_entry['atomic_codes'], atomic_code)
                ordered_append(memberships[atomic_code], canvas_key)
                ordered_append(ordered_atomic_codes, atomic_code)
                atomic_definitions[atomic_code] = atomic_indicator
                link_key = (source_code, atomic_code)
                if link_key in link_keys:
                    continue
                link_keys.add(link_key)
                canvas['atomic_links'].append({
                    'source_code': source_code,
                    'source_name': source_entry.get('name') or source_indicator.get('indicator_name', ''),
                    'atomic_code': atomic_code,
                    'atomic_name': atomic_indicator.get('indicator_name', ''),
                    'atomic_supplement': atomic_indicator.get('是否补录类', ''),
                    'atomic_sql_middle': atomic_indicator.get('sql_middle', ''),
                })
    canvas_context['memberships'] = dict(memberships)
    canvas_context['atomic_definitions'] = atomic_definitions
    canvas_context['db_definitions_by_code'] = definitions
    indicators = []
    for atomic_code in ordered_atomic_codes:
        indicator = atomic_definitions.get(atomic_code, {})
        indicators.append({
            'caliber_code': atomic_code,
            'indicator_name': indicator.get('indicator_name', ''),
            '是否补录类': indicator.get('是否补录类', ''),
            'is_supplement': bool(indicator.get('is_supplement')),
            'indicator_type': normalize_indicator_type(indicator.get('indicator_type', '')),
            'sql_middle': indicator.get('sql_middle', ''),
        })
    return canvas_context, indicators


def load_canvas_atomic_memberships(input_file):
    """读取“画布名称 -> 原子指标”关系；非 canvas-indicators 产物返回 None。"""
    context = load_canvas_delivery_context(input_file)
    return context.get('memberships') if context else None


def build_atomic_sql_output_paths(output_dir, caliber_code, canvas_memberships=None):
    filename = f"{caliber_code}_four_end_sql.md"
    if canvas_memberships is None:
        return [os.path.join(output_dir, filename)]
    canvas_names = canvas_memberships.get(caliber_code) or ['未匹配画布']
    return [os.path.join(output_dir, canvas_name, filename) for canvas_name in canvas_names]


def remove_existing_atomic_sql_outputs(output_dir, caliber_code, canvas_memberships=None):
    paths = build_atomic_sql_output_paths(output_dir, caliber_code, canvas_memberships)
    legacy_flat_path = os.path.join(output_dir, f"{caliber_code}_four_end_sql.md")
    if legacy_flat_path not in paths:
        paths.append(legacy_flat_path)
    for output_file in paths:
        if os.path.exists(output_file):
            os.remove(output_file)


CANVAS_DELIVERY_DETAIL_COLUMNS = [
    '画布名称', '画布ID', 'screen_id',
    '关联画布配置指标代码', '关联画布配置指标名称',
    '原子指标代码', '原子指标名称', '是否补录类', '指标类型',
    '事实表', '度量值',
    'ADS状态', 'ADS脚本信息',
    'DWS状态', 'DWS脚本信息',
    'HDW状态', 'HDW脚本信息',
    'ODS状态', 'ODS脚本信息',
    '错误信息', '脚本文件',
]

CANVAS_DELIVERY_STATUS_COLUMNS = ['指标代码', '指标名称', '是否补录类', '指标类型', '输出文件', 'ADS', 'DWS', 'HDW', 'ODS', '错误信息']
CANVAS_DELIVERY_ATOMIC_COLUMNS = [
    '指标id（caliber_code）', '指标名称（caliber_name）', '是否补录类', '指标类型',
    'ADS层计算脚本', 'DWS层计算脚本', 'HDW层计算脚本', 'ODS层计算脚本', '错误信息',
]
CANVAS_DELIVERY_COMPOSITE_COLUMNS = ['画布配置指标代码', '画布配置指标名称', '计算公式']


def display_delivery_path(path):
    """交付文件内优先使用相对内置运行时的路径。"""
    abs_path = os.path.abspath(str(path))
    try:
        rel_path = os.path.relpath(abs_path, SKILL_DIR)
        if rel_path != '..' and not rel_path.startswith(f'..{os.sep}'):
            return rel_path
    except ValueError:
        pass
    return abs_path


def unique_canvas_atomic_codes(canvas):
    codes = []
    for link in canvas.get('atomic_links', []):
        ordered_append(codes, link.get('atomic_code', ''))
    return codes


def summarize_layer_status(row):
    return (
        f"ADS={row.get('ADS', '') or '未生成'}，"
        f"DWS={row.get('DWS', '') or '未生成'}，"
        f"HDW={row.get('HDW', '') or '未生成'}，"
        f"ODS={row.get('ODS', '') or '未生成'}"
    )


def layer_sql_from_result(result, layer):
    key = f"{layer.lower()}_sql"
    return (result or {}).get(key) or ''


def build_default_summary_row(code, name='', supplement=''):
    return {
        '指标代码': code,
        '指标名称': name,
        '是否补录类': supplement,
        '指标类型': '',
        '输出文件': '',
        'ADS': '未生成',
        'DWS': '未生成',
        'HDW': '未生成',
        'ODS': '未生成',
        '错误信息': '未进入四端脚本生成结果',
    }


def build_canvas_link_groups(canvas):
    groups = {}
    for link in canvas.get('atomic_links', []):
        atomic_code = link.get('atomic_code', '')
        if not atomic_code:
            continue
        group = groups.setdefault(atomic_code, {
            'atomic_code': atomic_code,
            'atomic_name': link.get('atomic_name', ''),
            'atomic_supplement': link.get('atomic_supplement', ''),
            'source_codes': [],
            'source_names': [],
        })
        ordered_append(group['source_codes'], link.get('source_code', ''))
        ordered_append(group['source_names'], link.get('source_name', ''))
        if not group.get('atomic_name') and link.get('atomic_name'):
            group['atomic_name'] = link.get('atomic_name')
        if not group.get('atomic_supplement') and link.get('atomic_supplement'):
            group['atomic_supplement'] = link.get('atomic_supplement')
    return groups


def build_canvas_status_rows(canvas, summary_by_code, generation_by_code, summary_markdown_path):
    rows = []
    for code in unique_canvas_atomic_codes(canvas):
        detail = generation_by_code.get(code, {})
        indicator = detail.get('indicator') or {}
        row = dict(summary_by_code.get(code) or build_default_summary_row(
            code,
            indicator.get('indicator_name', ''),
            indicator.get('是否补录类', ''),
        ))
        row['输出文件'] = summary_markdown_path
        rows.append({column: row.get(column, '') for column in CANVAS_DELIVERY_STATUS_COLUMNS})
    return rows


def build_canvas_composite_rows(canvas):
    rows = []
    for source in canvas.get('config_indicators', {}).values():
        source_code = source.get('code', '')
        atomics = source.get('atomic_codes') or []
        formula = '/'.join(atomics)
        indicator_type = normalize_indicator_type(source.get('indicator_type', ''))
        is_composite = indicator_type == '2' or (
            not indicator_type and (
                len(atomics) > 1 or (len(atomics) == 1 and atomics[0] != source_code) or bool(source.get('formula'))
            )
        )
        if not source_code or not is_composite:
            continue
        rows.append({
            '画布配置指标代码': source_code,
            '画布配置指标名称': source.get('name', ''),
            '计算公式': formula or source.get('formula', ''),
        })
    return rows


def build_canvas_detail_rows(canvas, generation_by_code, summary_by_code, summary_markdown_path):
    groups = build_canvas_link_groups(canvas)
    rows = []
    for code in unique_canvas_atomic_codes(canvas):
        group = groups.get(code, {'source_codes': [], 'source_names': []})
        detail = generation_by_code.get(code, {})
        indicator = detail.get('indicator') or {}
        result = detail.get('result') or {}
        row = summary_by_code.get(code) or build_default_summary_row(
            code,
            indicator.get('indicator_name', group.get('atomic_name', '')),
            indicator.get('是否补录类', group.get('atomic_supplement', '')),
        )
        rows.append({
            '画布名称': canvas.get('display_name', ''),
            '画布ID': canvas.get('canvas_id', ''),
            'screen_id': canvas.get('screen_id', ''),
            '关联画布配置指标代码': '\n'.join(group.get('source_codes', [])),
            '关联画布配置指标名称': '\n'.join(group.get('source_names', [])),
            '原子指标代码': code,
            '原子指标名称': indicator.get('indicator_name') or group.get('atomic_name', ''),
            '是否补录类': row.get('是否补录类') or indicator.get('是否补录类') or group.get('atomic_supplement', ''),
            '指标类型': display_indicator_type(indicator.get('indicator_type', '')),
            '事实表': indicator.get('fact_table', ''),
            '度量值': indicator.get('fact_measure', ''),
            'ADS状态': row.get('ADS', ''),
            'ADS脚本信息': layer_sql_from_result(result, 'ADS'),
            'DWS状态': row.get('DWS', ''),
            'DWS脚本信息': layer_sql_from_result(result, 'DWS'),
            'HDW状态': row.get('HDW', ''),
            'HDW脚本信息': layer_sql_from_result(result, 'HDW'),
            'ODS状态': row.get('ODS', ''),
            'ODS脚本信息': layer_sql_from_result(result, 'ODS'),
            '错误信息': row.get('错误信息', ''),
            '脚本文件': summary_markdown_path,
        })
    return rows


def build_canvas_atomic_sheet_rows(canvas, generation_by_code, summary_by_code):
    rows = []
    groups = build_canvas_link_groups(canvas)
    for code in unique_canvas_atomic_codes(canvas):
        detail = generation_by_code.get(code, {})
        indicator = detail.get('indicator') or {}
        result = detail.get('result') or {}
        group = groups.get(code, {})
        row = summary_by_code.get(code) or build_default_summary_row(
            code,
            indicator.get('indicator_name', group.get('atomic_name', '')),
            indicator.get('是否补录类', group.get('atomic_supplement', '')),
        )
        rows.append({
            '指标id（caliber_code）': code,
            '指标名称（caliber_name）': indicator.get('indicator_name') or group.get('atomic_name', ''),
            '是否补录类': row.get('是否补录类') or indicator.get('是否补录类') or group.get('atomic_supplement', ''),
            '指标类型': display_indicator_type(indicator.get('indicator_type', '')),
            'ADS层计算脚本': layer_sql_from_result(result, 'ADS'),
            'DWS层计算脚本': layer_sql_from_result(result, 'DWS'),
            'HDW层计算脚本': layer_sql_from_result(result, 'HDW'),
            'ODS层计算脚本': layer_sql_from_result(result, 'ODS'),
            '错误信息': row.get('错误信息', ''),
        })
    return rows


def build_canvas_summary_rows(canvas, composite_rows, atomic_rows, status_rows):
    supplement_count = sum(1 for row in atomic_rows if row.get('是否补录类') == '是')
    non_supplement_count = len(atomic_rows) - supplement_count
    return [
        {'项目': '画布配置指标数量', '数量': len(canvas.get('config_indicators', {})), '说明': '从菜单画布指标明细识别的配置指标口径数'},
        {'项目': '复合指标数量', '数量': len(composite_rows), '说明': '存在递归依赖的画布配置指标'},
        {'项目': '递归可生成口径数量', '数量': len(atomic_rows), '说明': '复合公式递归展开后的去重原子/派生口径数'},
        {'项目': '非补录可生成口径数量', '数量': non_supplement_count, '说明': '参与四层脚本生成的原子/派生指标'},
        {'项目': '补录指标数量', '数量': supplement_count, '说明': '补录指标标记为跳过'},
    ]


def build_canvas_summary_markdown(canvas, generation_by_code, summary_by_code, generated_at):
    atomic_codes = unique_canvas_atomic_codes(canvas)
    full_generated_count = sum(
        1
        for code in atomic_codes
        if all((summary_by_code.get(code) or {}).get(layer) == '已生成' for layer in ('ADS', 'DWS', 'HDW', 'ODS'))
    )
    lines = [
        f"# {canvas.get('display_name', '')} 四层脚本汇总",
        "",
        f"- 画布名称：{canvas.get('display_name', '')}",
        f"- screen_id：{canvas.get('screen_id', '')}",
        f"- 画布 ID：{canvas.get('canvas_id', '')}",
        f"- 可生成口径数量（原子/派生）：{len(atomic_codes)}",
        f"- 四层全部生成指标数量：{full_generated_count}",
        f"- 生成时间：{generated_at}",
        "",
    ]
    groups = build_canvas_link_groups(canvas)
    for code in atomic_codes:
        detail = generation_by_code.get(code, {})
        indicator = detail.get('indicator') or {}
        result = detail.get('result') or {}
        group = groups.get(code, {})
        row = summary_by_code.get(code) or build_default_summary_row(
            code,
            indicator.get('indicator_name', group.get('atomic_name', '')),
            indicator.get('是否补录类', group.get('atomic_supplement', '')),
        )
        name = indicator.get('indicator_name') or group.get('atomic_name', '')
        lines.extend([
            f"## {code} {name}".rstrip(),
            "",
            f"- 是否补录类：{row.get('是否补录类') or indicator.get('是否补录类', '')}",
            f"- 指标类型：{row.get('指标类型') or display_indicator_type(indicator.get('indicator_type', ''))}",
            f"- fact_table：{indicator.get('fact_table', '')}",
            f"- fact_measure：{indicator.get('fact_measure', '')}",
            f"- 状态：{summarize_layer_status(row)}",
            "",
        ])
        for layer, title in (
            ('ADS', 'ADS 层计算脚本'),
            ('DWS', 'DWS 层计算脚本'),
            ('HDW', 'HDW 层计算脚本'),
            ('ODS', 'ODS 层计算脚本'),
        ):
            sql = layer_sql_from_result(result, layer)
            if not sql:
                continue
            lines.extend([
                f"### {title}",
                "",
                "```sql",
                sql.rstrip(),
                "```",
                "",
            ])
        if row.get('错误信息'):
            lines.extend([
                "### 未生成说明",
                "",
                row.get('错误信息', ''),
                "",
            ])
    return '\n'.join(lines).rstrip() + '\n'


def build_canvas_rule_markdown(canvas, summary_counts):
    display_name = canvas.get('display_name', '')
    output_folder = canvas.get('folder_name', '')
    return f"""# {display_name} 生成规则说明

## 1. 数据来源规则

- 画布名称：{display_name}。
- screen_id：{canvas.get('screen_id', '')}。
- 画布 ID：{canvas.get('canvas_id', '')}。
- 画布配置指标来自 `canvas-indicators` 解析出的菜单画布指标明细。
- 指标定义、事实表、度量字段、指标类型、计算方式、配置模式和 `sql_middle` 默认通过工具“数据源配置”的 ODR PostgreSQL 连接查询 `odr60` 指标定义表；只有显式选择 API 模式时才优先读取 `/prod-api/indicator/caliber/getIndicatorCaliberDefinition` 与 `/prod-api/appIndicator/previewSql`，接口失败后仍回查 ODR 备用定义。
- 四层表抽取逻辑使用 appIndicator ADS/DWS/DIM 表清单和启用节点 preview SQL 补齐。

## 2. 指标依赖展开规则

- 以画布配置指标口径代码为起点，默认按 ODR PostgreSQL 查询指标类型：2612 及以后版本读取 `odr60.app_indicator.indicator_type`（`0=原子`、`1=派生`、`2=复合`）；更早版本读取 `odr60.app_indicator_caliber_define.indicator_caliber_type`。只有显式选择 API 模式时才使用 `/prod-api/indicator/caliber/getIndicatorCaliberDefinition` 返回的 `indicatorType` / `indicatorCaliberType`。
- 内部依赖展开仍使用 `0/1/2` 标准码；交付清单和 `指标四层脚本明细.csv` 的 `指标类型` 展示为 `原子指标`、`派生指标`、`复合指标`。
- `calculation_type` 只表示指标计算方式：`0=计数去重`、`1=累加`、`-1=默认`，不得用于判断原子或复合。
- `depend_indicator`、`depend_index_json` 和 `cal_expression` 只作为复合指标查找子依赖的来源。
- 若同目录存在 `*画布原子指标依赖汇总.xlsx`，画布交付优先使用其中已展开的 `画布原子指标依赖` 映射，不再用旧的“待按 indicator_type 重建”占位明细覆盖真实原子指标。
- 类型 `0=原子`、`1=派生` 均作为可直接生成四端脚本的叶子口径；只有类型 `2=复合` 才递归展开为下级原子/派生口径。
- 同一原子指标在同一画布内去重；若被多个画布引用，则每个画布目录各输出一份交付记录。
- 复合指标清单中的计算公式规整到原子指标口径代码。

## 3. 四层脚本生成规则

- ADS：使用 appIndicator `previewSql` 返回的计算 SQL，兼容旧内部调用时使用 `sql_middle` 原始口径；只服务查询范围的医院过滤会被清理，`@hospital_key` / `@hospital_soid` / `@PC_HOSP_SCOPE_SOID` 占位条件和默认全量条件 `HOSPITAL_KEY IN (-1) OR -1 IN (-1)` 不进入 ADS 生成脚本，清理后如果 `GROUP BY` 只剩 `dept_key`、`hospital_key`、`hospital_soid`、`hosp_scope_soid`、`time_key` 这类查询维度字段也会删除。
- DWS：基于 ADS 表抽取逻辑反推 DWS 来源表和度量表达式；ADS 指标表达式里的裸度量字段必须能在 ADS source_sql 输出字段中找到，否则 DWS 层直接报字段映射失败，禁止生成不可证明 SQL。ADS WHERE 条件投影到 DWS 字段后，如果该字段未在 DWS source_sql 输出字段中找到，也按 DWS 未生成处理，避免生成会在 HDW 反推时断链的半成品脚本。
- DWS 有序集聚合：如果 ADS 计算 SQL 在内层 SELECT 定义 `diff_minutes` 这类派生别名，再由外层 `PERCENTILE_CONT ... WITHIN GROUP` 引用，生成器会先把别名展开到 ADS 输出字段，再投影到 DWS 来源字段；`WITHIN` 等有序集聚合关键字不参与裸字段校验。
- DWS 聚合投影：如果 ADS 指标是外层 `SUM(ADS字段)`，且该 ADS 字段在 source_sql 中来源于 `MAX/MIN/SUM/COUNT/AVG` 等聚合表达式，则保留来源 `GROUP BY`，内层先生成 `DWS_METRIC_VALUE`，外层再汇总为 `DWS_VALUE`；但度量可证明为单一 `COUNT(DISTINCT 明细键)` 时会折叠为直接 `COUNT(DISTINCT 明细键)`，不保留 ADS 维度分组；查询时间和可证明过滤条件下推到内层，避免单个聚合值被误当作 DWS 结果。
- DWS 特例：如果 ADS 层计算 SQL 的 `FROM` / `JOIN` 直接包含 `DWS_` 开头的表，则 DWS 层复用 ADS 层计算 SQL 的实际执行主体，不再强制通过 ADS 表 `source_sql` 投影。
- DWS 时间字段：通过 ADS 表 `source_sql` 反推 DWS 层时，`TIME_KEY` 必须能从 ADS 抽取 SELECT 中明确还原到可见 DWS 来源字段；允许识别裸字段、可忽略 WNBI 包装函数、`CAST(<DWS别名>.<字段> AS <类型>) AS TIME_KEY`、按当前 DWS 来源别名唯一回退的 `COALESCE` 表达式，以及顶层 `JOIN` 中另一个可见 DWS 表字段；ADS 抽取链路中仅用于增量重算时间范围的 `TMP_*_INCREMENTTIME` 临时表 JOIN 必须剥离，由 DWS 校验 SQL 的 `@kssj`/`@jssj` 时间条件承接；禁止默认猜测时间字段。
- 跨层查询时间：投影 `@kssj` / `@jssj` 过滤时，时间字段必须能追溯到真实表字段；若字段直接或通过派生别名定义为 `NOW()`、`CURRENT_DATE - 1`、`CURRENT_TIMESTAMP` 等默认时间表达式，当前层按未生成处理，并记录为“来源层时间字段字段名给的是默认表达式，目标层不可追溯”，例如 `dws层时间字段SNAPSHOT_AT给的是CURRENT_DATE - 1，HDW层不可追溯。`。若查询窗口投影为 `DIM_TIME.TIME_KEY BETWEEN @kssj AND @jssj`，该字段按维表展开的快照时间处理，当前层同样按不可追溯停止生成，提示为 `dws层时间字段TIME_KEY给的是DIM_TIME.TIME_KEY（快照），HDW层不可追溯。`。
- 常量指标：无 ADS 事实表，且 `sql_middle` / ADS 层计算 SQL 不读取任何来源表、也不直接读取 DWS 表时，只生成 ADS 层原始常量 SQL；DWS、HDW、ODS 三层不生成计算 SQL，状态和提示统一标记为 `常量指标，无需生成`。
- 三方中间库模式：若 HDW 计算 SQL 主表缺少 source_sql，且 DF 作业清单中只能按 `WN_<HDW表名>` 找到对应子作业，则认为该 HDW 表依赖三方中间库；若 HDW 派生 JOIN 的未投影字段只能按 `WN_<JOIN表名>` 找到对应子作业，或 JOIN 表旧 DF source_sql 直接读取 `WN_*` 中间库表，同样按中间库模式处理；ODS 层不生成计算 SQL，状态和提示统一标记为 `中间库、不生成`。
- HDW：基于 DWS 表抽取逻辑反推 HDW 来源表和度量表达式。
- 旧 DF 父作业定位：缺失 HDW source_sql 时，只从 `source_sql/datafactory_job_relations.json` 按子作业名反查真实父作业；命中 `parent_job_id` 时按父作业 ID 刷新，未命中清单时不按表名前缀或硬编码父作业名猜测刷新。
- 旧 DF / source_sql 清洗：删除增量运行时过滤后会修复 `0GROUP BY` 这类子句粘连；旧 DF 的 `${lowerbound}` / `${upperbound}` 增量窗口占位会按增量过滤剥离，不进入最终核对 SQL；同一短别名在 UNION 或嵌套作用域对应多张表时，禁止把该别名全局替换成单一表名，避免生成不可见表引用；最终度量、分组和过滤表达式会回写到当前查询顶层真正可见的表别名。过滤仍引用内层 TMP/TEMP 别名时，优先改写为唯一派生表已输出的同名字段；只有唯一内层作用域可承接时才下推。单来源子查询仅有一个不可见误用别名时改写为该子查询唯一来源别名，多来源或多歧义继续拒绝；跨层投影出的 `MAX/SUM/COUNT/AVG/MIN` 聚合过滤条件会写入 `HAVING`，不写入 `WHERE`。
- HDW 静态校验：最终 HDW SQL 的 `FROM` / `JOIN` 禁止引用任何 `DIM_*` 表；如果仍需要 `DIM_TIME` 等维表承接计算，HDW 层按未生成处理。
- HDW 直接反推：通过 DWS 表 `source_sql` 直接反推 HDW 层时，如果度量或过滤条件引用受控维表 KEY（例如 `DIM_OPER_GRADE.OPER_GRADE_KEY`），会先查询正式维表 KEY 对应自然编码，再结合 DWS source_sql 的抽取 JOIN 投影到真实 HDW 字段；若来源 SELECT 被内联为派生表，度量和过滤条件会继续改写到当前顶层可见别名。外层缺失的派生输出字段若已在派生 SELECT 的 WHERE/JOIN/窗口作用域由唯一可见来源以同名字段引用，会补成显式同名输出；多个可能来源时仍拒绝；聚合过滤条件化简后若出现 `MAX/MIN/SUM/AVG/COUNT` 前缀误附着到真实表名或可见别名前，也会先按当前查询可见作用域归一化，避免把内层基表别名追加到外层不可见作用域。
- HDW 派生聚合 JOIN：上一层 DWS 计算 SQL 的度量表达式如果引用 `JOIN (SELECT ... FROM DWS_x ... GROUP BY ...) alias` 这类顶层派生聚合子查询，且派生子查询只读取单一 DWS 表、该 DWS 表存在可用 `source_sql`、聚合输出字段和 GROUP BY/JOIN 键都能唯一投影到 HDW 字段，则允许把派生聚合子查询同步投影为 HDW 派生子查询后再生成 HDW SQL；如果度量表达式只引用派生 JOIN 别名，会继续使用 JOIN/WHERE 中的主 DWS 字段定位主来源 SELECT，不把 `VTE_DEDUP` 这类派生别名当作实体 DWS 表查 source_sql；`MAX(COALESCE(CASE WHEN ... THEN 1 ELSE 0 END, 0))` 这类数值 flag 聚合保持 `MAX`，不会误改写为 `BOOL_OR`；无法证明来源表、字段映射、分组字段或 JOIN 条件时仍保持未生成。
- HDW 普通 DWS JOIN 投影：如果主 DWS source_sql 先落 `TMP/TEMP` 再插入目标 DWS，而上一层 DWS 计算 SQL 又普通 `LEFT JOIN ODR60.DWS_*` 取补充字段，生成器会把主表临时链路内联为 `FROM (<真实 HDW SELECT>) SRC`，再只对度量或 JOIN ON 实际引用的 DWS JOIN 表读取其 source_sql 并投影成 HDW 派生 JOIN；JOIN ON 主表字段落到 `SRC` 可见字段，右表字段由派生 JOIN 输出承接。找不到 JOIN 表 source_sql、字段无法投影或 ON 条件无法同时投影时仍按 HDW 未生成处理，不按表名猜来源。
- HDW TMP/TEMP 过滤投影：DWS source_sql 先落 `TMP/TEMP`、最终 INSERT 又包一层 `ROW_NUMBER` 去重派生查询时，HDW 过滤条件投影会先展开 `S.FIELD` 这类最终派生字段，再识别 `SRC` 等临时表别名继续追到真实 HDW 来源字段。
- HDW 聚合投影：上一层 DWS 为 `DWS_METRIC_ROW` 两层查询时，HDW 会投影内层 `DWS_METRIC_VALUE`、WHERE 和 GROUP BY 到内联后的 DWS source_sql；仅服务维度键转换且已有自然编码分组的 DIM JOIN 会剔除；对 `DIM_ANES`、`DIM_ENCOUNTER_TYPE`、`DIM_DEPT`、`DIM_WARD`、`DIM_DOCTOR`、`DIM_OPER_GRADE`、`DIM_DRGS_DICT_TYPE`、`DIM_DRGS_RISK_LVL`、`DIM_HOSPITAL`、`DIM_HOSP_DISCHARGED_WAY`，如果维度键分组投影只来自该受控维表，且当前来源 SELECT 顶层 WHERE 没有引用该维表字段过滤，会跳过该分组并删除对应 LEFT JOIN，若 WHERE 使用该维表列过滤则不忽略；若内层 `GROUP BY` 同时混用主 DWS 字段和非主 DWS JOIN 字段，但投影后无法在主 DWS source_sql 的可见字段范围证明，也按上一层补维度分组跳过；投影后只剩 `''`、`0`、`NULL` 或 `CAST(<常量> AS 类型)` 的常量分组会跳过，不写入最终 GROUP BY；`COUNT(1)` 这类纯行数内层聚合会折叠为直接 HDW 计数，并把派生别名过滤展开到真实 HDW 表字段，避免 ODS 反推丢失业务时间过滤；`DIM_OPER_GRADE.OPER_GRADE_KEY` 参与度量或过滤时，会先查询正式维表 KEY->NO 映射，再结合 DWS source_sql 的抽取 JOIN 改写为真实 HDW 字段条件，禁止按 KEY 猜测编码；DWS source_sql 先落 TMP/TEMP 后再由派生表插入 DWS 时，维表键会继续回写到顶层派生别名的可见字段，避免最终 SQL 泄漏内层基表别名；无列清单的 `INSERT INTO TMP/TEMP SELECT` 会按前置 `CREATE TABLE` 字段顺序补齐临时表字段映射；裸度量字段若未在 DWS source_sql 输出字段中找到，会提前报字段映射失败，不再误报 DIM 静态校验；后续 ODS 过滤条件投影会递归展开 `HDW_METRIC_ROW`、`A_SRC` 等嵌套派生别名，再继续映射到真实 ODS 字段；运行日过滤会剥离，`WNBI_DATE` 分组会改写为 `CAST(... AS date)`；内联后若形成 `FROM (<source SELECT>) SRC` 派生表，只保留指标、过滤、分组实际引用的输出列，并删除只服务被裁剪列的 `LEFT JOIN`。
- HDW 主 DWS 骨架兜底：上一层 DWS 度量表达式来自 JOIN/DIM 表，或属于 `COUNT(1)` 等无字段限定符度量，但过滤条件来自主 DWS 表且普通来源查询无法承接过滤时，允许回退到主 DWS 表 `source_sql` 的最终 INSERT SELECT 作为 HDW 生成骨架；必须先受控内联唯一 TMP/TEMP 链路，最终 SQL 不能引用物理 TMP/TEMP 来源，度量别名、JOIN/DIM 字段和过滤条件都必须在顶层作用域可见。度量实际引用 `DIM_DRGS_DICT_TYPE` 这类字典 JOIN 时，不以 DIM 表作为主来源，而是保留主 DWS 病例集合，并把参与度量的 DIM JOIN 替换成其真实 HDW 来源派生表。生成后的纯计数性能优化会删除不再参与指标和过滤的外层 LEFT JOIN/DIM，避免把 DWS 落表维表 JOIN 带入校验 SQL。
- 旧 DF 组织与最终投影门禁：同一目标表存在多个 `org_<组织ID>` 缓存时先匹配当前 `datafactory_org_id`；配置组织后直接拒绝其他 `org_*` 目录的候选，目标组织未命中时不得跨组织降级，只有不位于任何 `org_*` 目录的公共缓存可继续作为共享来源；未配置组织且存在多个同分候选时，按稳定文件路径排序保留第一个候选。受约束 ODS 重生成只接受所选脚本中的唯一最终 target projection，并要求全部 HDW `required_fields` 可沿落表投影形成完整字段闭包；多写、缺列、循环依赖或跨组织表达式不按指标代码或字段名猜测替换。
- ODS：基于 HDW source_sql 反推；若 HDW 缺少 source_sql，则使用旧 DataFactory 子作业 SQL 反推。读取旧 DataFactory Markdown 时，显式 `source_sql_dir` 优先，运行时默认目录没有缓存时会补扫仓库根目录 `source_sql/datafactory_old_job`；同一缓存目录内同一目标表命中多份 Markdown 时，优先选择目标表落表字段覆盖更完整的脚本，字段数相同时目标表后缀专属文件优先，避免父作业宽脚本短版覆盖完整子作业脚本。多个同优先级 ODS 候选允许按候选排序取一个能解析出非 TMP/TEMP `FROM` / `JOIN` 来源表的 SELECT 兜底生成；若最终来源落在当前测试库明确不可执行的旧系统 schema（如 `ACIS`、`CIS56_TEST`、`WIN60_994494`），ODS 层标记为 `ODS源表测试库不可用，ODS层不生成`，不交付必然执行失败的 SQL；旧 DF 链路切换为 `WITH` CTE 后，若对已渲染 CTE 文本投影过滤条件失败，但原 HDW source_sql 能投影到最终临时表可见字段，会回退使用原 source_sql 的最终字段投影；临时链中直接引用 `public.*QCTAG*` 质控中间表时，能从 DF 作业清单反查并取得 source_sql 的表会展开为同名 CTE；旧 DF 脚本即使是无 INSERT 的 select-only 脚本，也只有在不直接读取 `WN_*` 中间库表时才会按输出字段投影为 CTE，若来源是 `HDW_MID_CS.WN_*` 等中间库上传表，则 ODS 层按 `中间库、不生成` 处理；缺少本地缓存且当前开启实时刷新时会沿用本轮生成刷新上下文按作业清单补取，覆盖多源 ODS 的主表派生别名链路，避免残留 public QCTAG 结果表作为 ODS 来源；附加过滤条件投影后仍引用当前 ODS 查询不可见别名时跳过该条件，不再阻断 ODS SQL 生成；若外层 `SUM(CASE...)` 内部含聚合函数，则保留来源 `GROUP BY`，内层先生成 `ODS_METRIC_VALUE`，外层再汇总为 `ODS_VALUE`；旧 DataFactory HDW 主表抽取脚本缺少 HDW 指标表达式使用字段时，会先检查这些字段是否来自已生成 HDW SQL 的可证明 JOIN 表；JOIN 表存在旧 DF source_sql 且能按原 JOIN/WHERE 重组多表 ODS CTE 时继续生成 ODS；如果这些字段限定表都只能按 `WN_<表名>` 命中 DF 子作业，或限定表 source_sql 直接读取 `WN_*` 中间库表，ODS 层状态标记为 `中间库、不生成`；否则标记为 `HDW源字段不可追溯，ODS层不生成：<字段列表>`，不猜测生成；无法投影字段或找不到 ODS 来源时仍保持未生成。
- ODS 派生别名过滤：HDW 顶层来源是复用别名的派生查询时，ODS 反推会先递归展开派生输出字段，再投影到真实 HDW/ODS 来源字段；展开成无表别名字段后不会回退使用原始派生别名，避免把 `T.IS_DEL` 里的 `T` 当作物理表查 source_sql。若 HDW 主来源是 `FROM (<真实 HDW SELECT>) SRC`，ODS 多源 CTE 会把 `SRC` 识别为主 HDW 表的可见别名，先用旧 DF source_sql 生成原始来源 CTE，再按派生 SELECT 中的字段变换重建 `SRC` 输出字段，例如保留 `DISCHARGE_AT AS DISCHARGED_AT` 和 flag 数值化 CASE。能解析为派生 `ROW_NUMBER() OVER (...) AS RN` 的 `A.RN = 1` 会把窗口字段投影到 ODS 明细来源，先在明细派生层完成 RN 去重，再由外层计算 ODS_VALUE；无法唯一证明时继续按未生成处理，不静默丢弃去重条件。
- 对无法证明的字段映射不做默认猜测；只生成可证明层，并在状态中记录错误。

## 4. 交付文件规则

- 输出目录：当前工具内置脚本运行时的 `output/{output_folder}/`。
- 本画布目录与既有 output/门诊管理医疗质量控制指标24_2025版-skills 同层级。
- `output/质量指标-2025/` 只保留菜单解析、画布指标清单和原子指标清单等批量中间产物。
- 不保留 `four_end_sql/` 分散原子指标脚本作为最终交付文件。
- 画布输出文件夹固定保留 4 个最终文件：`{display_name}_交付清单.xlsx`、`{display_name}_四层脚本汇总.md`、`{display_name}_指标四层脚本明细.csv`、`{display_name}_生成规则说明.md`。

## 5. CSV 输出规则

- CSV 每行对应一个去重后的原子口径指标。
- CSV 列包含画布名称、画布 ID、screen_id、关联画布配置指标、原子指标定义信息、事实表、度量值、ADS/DWS/HDW/ODS 每层状态和脚本文本、错误信息、脚本文件。
- CSV 的 `指标类型` 列输出中文说明：`原子指标`、`派生指标`、`复合指标`；内部判断使用 `indicator_type` / `indicatorType` 标准码。
- CSV 的 `脚本文件` 列统一填写本画布顶层四层脚本汇总 Markdown。

## 6. 交付清单 Excel 输出格式约束

- 本次识别画布配置指标 {summary_counts.get('config_count', 0)} 个，复合指标 {summary_counts.get('composite_count', 0)} 个，原子指标 {summary_counts.get('atomic_count', 0)} 个。
- `交付清单.xlsx` 固定保留 sheet：`汇总`、`四端脚本生成状态`、`复合指标清单`、`原子指标清单`。
- 不输出 `递归依赖清单` sheet；旧名称 `生成状态` 不再使用，统一为 `四端脚本生成状态`。
- `复合指标清单` 固定列：`画布配置指标代码`、`画布配置指标名称`、`计算公式`。
- `原子指标清单` 固定列：`指标id（caliber_code）`、`指标名称（caliber_name）`、`是否补录类`、`指标类型`、`ADS层计算脚本`、`DWS层计算脚本`、`HDW层计算脚本`、`ODS层计算脚本`、`错误信息`。
"""


def write_canvas_delivery_outputs(canvas_context, generation_by_code, summary_rows):
    """按画布写出四个最终交付文件，并返回指标代码到汇总 Markdown 的映射。"""
    import pandas as pd

    generated_at = datetime.now().strftime('%Y-%m-%d %H:%M:%S')
    summary_by_code = {row.get('指标代码', ''): row for row in summary_rows if row.get('指标代码')}
    output_paths_by_code = defaultdict(list)

    for canvas in canvas_context.get('canvases', {}).values():
        canvas_dir = os.path.join(canvas_context['delivery_root'], canvas.get('folder_name', '未命名画布'))
        os.makedirs(canvas_dir, exist_ok=True)
        display_name = canvas.get('display_name', '未命名画布')
        summary_md_path = os.path.join(canvas_dir, f"{display_name}_四层脚本汇总.md")
        detail_csv_path = os.path.join(canvas_dir, f"{display_name}_指标四层脚本明细.csv")
        delivery_xlsx_path = os.path.join(canvas_dir, f"{display_name}_交付清单.xlsx")
        rule_md_path = os.path.join(canvas_dir, f"{display_name}_生成规则说明.md")
        summary_md_display = display_delivery_path(summary_md_path)

        detail_rows = build_canvas_detail_rows(canvas, generation_by_code, summary_by_code, summary_md_display)
        status_rows = build_canvas_status_rows(canvas, summary_by_code, generation_by_code, summary_md_display)
        composite_rows = build_canvas_composite_rows(canvas)
        atomic_rows = build_canvas_atomic_sheet_rows(canvas, generation_by_code, summary_by_code)
        summary_sheet_rows = build_canvas_summary_rows(canvas, composite_rows, atomic_rows, status_rows)

        with open(summary_md_path, 'w', encoding='utf-8') as f:
            f.write(build_canvas_summary_markdown(canvas, generation_by_code, summary_by_code, generated_at))

        pd.DataFrame(detail_rows, columns=CANVAS_DELIVERY_DETAIL_COLUMNS).to_csv(
            detail_csv_path,
            index=False,
            encoding='utf-8-sig',
        )

        with pd.ExcelWriter(delivery_xlsx_path, engine='openpyxl') as writer:
            pd.DataFrame(summary_sheet_rows, columns=['项目', '数量', '说明']).to_excel(writer, sheet_name='汇总', index=False)
            pd.DataFrame(status_rows, columns=CANVAS_DELIVERY_STATUS_COLUMNS).to_excel(writer, sheet_name='四端脚本生成状态', index=False)
            pd.DataFrame(composite_rows, columns=CANVAS_DELIVERY_COMPOSITE_COLUMNS).to_excel(writer, sheet_name='复合指标清单', index=False)
            pd.DataFrame(atomic_rows, columns=CANVAS_DELIVERY_ATOMIC_COLUMNS).to_excel(writer, sheet_name='原子指标清单', index=False)

        summary_counts = {
            'config_count': len(canvas.get('config_indicators', {})),
            'composite_count': len(composite_rows),
            'atomic_count': len(atomic_rows),
        }
        with open(rule_md_path, 'w', encoding='utf-8') as f:
            f.write(build_canvas_rule_markdown(canvas, summary_counts))

        for code in unique_canvas_atomic_codes(canvas):
            ordered_append(output_paths_by_code[code], summary_md_display)

    return dict(output_paths_by_code)


def build_atomic_indicator_dependency_rows(indicators, extract_logic):
    """为原子指标生成去重后的 ADS/DWS/HDW/ODS 依赖表清单行。"""
    rows = []
    datafactory_source_map = load_datafactory_old_job_source_sql_map()
    datafactory_refresh_attempted = False
    for indicator in indicators:
        ads_table = find_ads_table_for_indicator(indicator)
        dws_tables = find_dws_tables_for_ads(ads_table, extract_logic)
        row = {
            '指标id': indicator.get('caliber_code', ''),
            '指标名称': indicator.get('indicator_name', ''),
            'ADS表': ads_table,
        }
        dependency_values = {
            'DWS表': [],
            'HDW表': [],
            'ODS表': [],
            'ODS缺失原因': [],
        }

        def add_dependency(column, value):
            if value and value not in dependency_values[column]:
                dependency_values[column].append(value)

        if not dws_tables:
            rows.append({**row, 'DWS表': '', 'HDW表': '', 'ODS表': ''})
            continue

        for dws_table in dws_tables:
            add_dependency('DWS表', dws_table)
            hdw_tables = find_hdw_tables_for_dws_table(dws_table, extract_logic)
            if not hdw_tables:
                continue

            for hdw_table in hdw_tables:
                add_dependency('HDW表', hdw_table)
                hdw_table_upper = hdw_table.upper()
                hdw_mapping = extract_logic.get(hdw_table_upper, {})
                if (
                    not hdw_mapping.get('source_sql', '')
                    and not datafactory_source_map.get(hdw_table_upper, '')
                    and not datafactory_refresh_attempted
                ):
                    datafactory_source_map = load_datafactory_old_job_source_sql_map_with_refresh(
                        hdw_table,
                        datafactory_source_map=datafactory_source_map,
                    )
                    datafactory_refresh_attempted = True
                ods_tables, missing_reason = resolve_ods_dependency_for_hdw_table(
                    hdw_table,
                    extract_logic,
                    datafactory_source_map=datafactory_source_map,
                )
                add_dependency('ODS缺失原因', missing_reason)
                if not ods_tables:
                    continue

                for ods_table in ods_tables:
                    add_dependency('ODS表', ods_table)

        rows.append({
            **row,
            'DWS表': '\n'.join(dependency_values['DWS表']),
            'HDW表': '\n'.join(dependency_values['HDW表']),
            'ODS表': '\n'.join(dependency_values['ODS表']),
            'ODS缺失原因': '\n'.join(dependency_values['ODS缺失原因']),
        })
    return rows


def save_atomic_dependency_table(rows, output_file):
    """保存原子指标依赖表清单，支持 xlsx/csv/json。"""
    import pandas as pd

    output_file = str(output_file)
    output_dir = os.path.dirname(os.path.abspath(output_file))
    if output_dir:
        os.makedirs(output_dir, exist_ok=True)

    df = pd.DataFrame(rows, columns=['指标id', '指标名称', 'ADS表', 'DWS表', 'HDW表', 'ODS表', 'ODS缺失原因'])
    ext = os.path.splitext(output_file)[1].lower()
    if ext == '.csv':
        df.to_csv(output_file, index=False, encoding='utf-8-sig')
    elif ext == '.json':
        df.to_json(output_file, orient='records', force_ascii=False, indent=2)
    else:
        df.to_excel(output_file, sheet_name='原子指标依赖表', index=False, engine='openpyxl')
        from openpyxl import load_workbook
        from openpyxl.styles import Alignment
        from openpyxl.utils import get_column_letter

        wb = load_workbook(output_file)
        ws = wb['原子指标依赖表']
        ws.freeze_panes = 'A2'
        for row in ws.iter_rows():
            for cell in row:
                cell.alignment = Alignment(vertical='top', wrap_text=True)
        for col_idx in range(1, ws.max_column + 1):
            max_len = 0
            for row_idx in range(1, ws.max_row + 1):
                value = ws.cell(row_idx, col_idx).value
                if value is None:
                    continue
                max_len = max(max_len, *(len(part) for part in str(value).splitlines()))
            ws.column_dimensions[get_column_letter(col_idx)].width = min(max(max_len + 2, 10), 48)
        wb.save(output_file)
    return output_file


def generate_atomic_dependency_table(input_file, output_file, extract_logic, sheet_name='原子指标清单'):
    indicators = load_atomic_indicators_from_excel(input_file, sheet_name=sheet_name)
    rows = build_atomic_indicator_dependency_rows(indicators, extract_logic)
    save_atomic_dependency_table(rows, output_file)
    return rows


def build_four_end_sql_output(indicator, database, ads_sql=None, dws_sql=None, hdw_sql=None, ods_sql=None):
    """构建单指标四端 SQL Markdown 输出。"""
    run_date = os.environ.get("RUN_DATE") or date.today().isoformat()
    output = f"""-- =====================================================
-- 指标 SQL 生成
-- 口径代码：{indicator['caliber_code']}
-- 指标名称：{indicator['indicator_name']}
-- 生成时间：{run_date}
-- 数据源：数据库实时抽取逻辑 + {database} 指标元数据
-- =====================================================

"""
    if ads_sql:
        output += ads_sql + "\n"
    if dws_sql:
        output += dws_sql + "\n"
    if hdw_sql:
        output += hdw_sql + "\n"
    if ods_sql:
        output += ods_sql + "\n"
    return output


CONSTANT_INDICATOR_SKIP_STATUS = '常量指标，无需生成'
SUPPLEMENT_INDICATOR_SKIP_STATUS = '补录指标，无需生成'
INTERMEDIATE_LIBRARY_ODS_SKIP_STATUS = '中间库、不生成'
INTERMEDIATE_LIBRARY_TABLES_FILENAME = 'intermediate_library_tables.json'


def load_intermediate_library_hdw_tables(db_config=None):
    """读取环境级中间库上传表清单：source_sql/intermediate_library_tables.json。

    文件格式：{"tables": ["SSR_QCTAG_PROJ_TRANS", ...]} 或直接 JSON 数组。
    用于 DF 作业清单未登记 WN_ 上传作业、但业务已确认是中间库表的情况。
    """
    source_sql_dir = resolve_source_sql_dir(db_config if db_config is not None else CURRENT_DB_CONFIG)
    path = os.path.join(source_sql_dir, INTERMEDIATE_LIBRARY_TABLES_FILENAME)
    if not os.path.isfile(path):
        return frozenset()
    try:
        with open(path, 'r', encoding='utf-8') as handle:
            data = json.load(handle)
    except (OSError, ValueError):
        return frozenset()
    if isinstance(data, dict):
        items = data.get('tables') or data.get('hdw_tables') or []
    elif isinstance(data, list):
        items = data
    else:
        items = []
    return frozenset(
        normalize_datafactory_target_table_name(str(item))
        for item in items
        if str(item).strip()
    )


def is_intermediate_library_hdw_table(table_name, db_config=None):
    """HDW 表是否在环境级中间库表清单中。"""
    normalized = normalize_datafactory_target_table_name(table_name)
    if not normalized:
        return False
    return normalized in load_intermediate_library_hdw_tables(db_config)
UNTRACEABLE_HDW_SOURCE_ODS_SKIP_STATUS = 'HDW源字段不可追溯，ODS层不生成'
CONSTANT_INDICATOR_SKIP_REASONS = {
    'DWS': CONSTANT_INDICATOR_SKIP_STATUS,
    'HDW': CONSTANT_INDICATOR_SKIP_STATUS,
    'ODS': CONSTANT_INDICATOR_SKIP_STATUS,
}
SUPPLEMENT_INDICATOR_SKIP_REASONS = {
    layer: SUPPLEMENT_INDICATOR_SKIP_STATUS
    for layer in ('ADS', 'DWS', 'HDW', 'ODS')
}


def format_untraceable_hdw_source_ods_skip_status(untraceable_fields=None):
    fields = [field for field in ordered_unique_upper(untraceable_fields or []) if field]
    if not fields:
        return UNTRACEABLE_HDW_SOURCE_ODS_SKIP_STATUS
    return f"{UNTRACEABLE_HDW_SOURCE_ODS_SKIP_STATUS}：" + "、".join(fields)


def source_sql_reads_wn_intermediate_table(source_sql):
    """识别旧 DF 子作业 SQL 是否直接读取 WN_* 中间库表。"""
    select_sql = extract_select_from_source_sql(strip_sql_line_comments(source_sql or ''))
    if not select_sql:
        return False
    alias_to_table, _table_to_alias = extract_table_alias_map(select_sql)
    for table_name in alias_to_table.values():
        if normalize_datafactory_target_table_name(table_name).startswith('WN_'):
            return True
    return False


def datafactory_table_has_wn_intermediate_source(table_name, extract_logic=None, datafactory_source_map=None):
    table_name = normalize_datafactory_target_table_name(table_name)
    if not table_name:
        return False
    mapping = (extract_logic or {}).get(table_name, {})
    if (
        mapping.get('source_sql_source') == 'datafactory_old_job'
        and source_sql_reads_wn_intermediate_table(mapping.get('source_sql'))
    ):
        return True
    source_sql = (datafactory_source_map or {}).get(table_name)
    return source_sql_reads_wn_intermediate_table(source_sql)


def all_untraceable_hdw_fields_from_wn_intermediate_tables(
    untraceable_fields,
    sql_dir=None,
    extract_logic=None,
    datafactory_source_map=None,
):
    """未投影字段若全部来自 WN_* 中间库来源表，则归类为三方中间库模式。"""
    fields = ordered_unique_upper(untraceable_fields or [])
    if not fields:
        return False
    source_tables = []
    for field in fields:
        qualified = parse_simple_qualified_field(field)
        if not qualified:
            return False
        table_name, _field_name = qualified
        source_tables.append(table_name)
    if not source_tables:
        return False
    return all(
        bool(infer_wn_intermediate_relation_for_hdw_table(table_name, sql_dir=sql_dir))
        or datafactory_table_has_wn_intermediate_source(
            table_name,
            extract_logic=extract_logic,
            datafactory_source_map=datafactory_source_map,
        )
        for table_name in ordered_unique_upper(source_tables)
    )


def is_constant_indicator_without_downstream(indicator, extract_logic=None, ads_sql=None):
    """识别无事实表、无需继续追溯 DWS/HDW/ODS 的常量/系数指标。"""
    if indicator.get('fact_table'):
        return False
    extract_logic = extract_logic or {}
    if find_direct_dws_table_from_custom_sql(indicator, extract_logic):
        return False
    if ads_sql and find_direct_dws_tables_from_generated_ads_sql(ads_sql, extract_logic):
        return False

    sql_body = extract_generated_layer_sql_body(ads_sql) if ads_sql else (indicator.get('sql_middle') or '')
    source_tables = extract_source_tables_from_sql(sql_body)
    if source_tables:
        if set(ordered_unique_upper(source_tables)) <= {'DIM_TIME'}:
            return True
        return False
    return bool(sql_body.strip())


def layer_status_from_result(result, layer):
    """按生成结果返回层状态，支持不同类型的跳过状态。"""
    sql_key = f"{layer.lower()}_sql"
    if result.get(sql_key):
        return '已生成'
    skip_message = (result.get('layer_skips') or {}).get(layer)
    if skip_message:
        return skip_message
    return '未生成'


def format_layer_messages(layer_errors, layer_skips=None):
    """格式化失败和跳过说明，写入状态表说明列。"""
    messages = []
    for layer, message in (layer_errors or {}).items():
        messages.append(f"{layer}: {message}")
    for layer, message in (layer_skips or {}).items():
        messages.append(f"{layer}: {message}")
    return '; '.join(messages)


def _maybe_apply_odsgen_v2(ods_sql, hdw_sql, indicator):
    """Phase 1: optionally replace ODS with the T1 v2 emitter (config-gated)."""
    mode = str((CURRENT_DB_CONFIG or {}).get('ods_generator') or 'legacy').strip().lower()
    if mode not in {'v2', 'shadow'} or not ods_sql:
        return ods_sql
    try:
        import os as _os
        import sys as _sys
        runtime_root = _os.path.dirname(_os.path.dirname(_os.path.abspath(__file__)))
        if runtime_root not in _sys.path:
            _sys.path.insert(0, runtime_root)
        try:
            from odsgen.adapter import maybe_generate_v2
            from odsgen.model import OdsRequest
            from odsgen.parser import parse_hdw_metric
            from odsgen.pipeline import generate_from_source_sql
            from odsgen.source_lookup import find_source_sql_text
        except ImportError:
            from app.script_runtime.odsgen.adapter import maybe_generate_v2
            from app.script_runtime.odsgen.model import OdsRequest
            from app.script_runtime.odsgen.parser import parse_hdw_metric
            from app.script_runtime.odsgen.pipeline import generate_from_source_sql
            from app.script_runtime.odsgen.source_lookup import find_source_sql_text
        candidates = []
        result = maybe_generate_v2(ods_sql, hdw_sql, indicator, mode)
        if result and result.ok:
            candidates.append(result)
        try:
            hdw_metric = parse_hdw_metric(hdw_sql)
            source_sql_text = find_source_sql_text(
                str((CURRENT_DB_CONFIG or {}).get('source_sql_dir') or ''), hdw_metric.table
            )
            if source_sql_text:
                source_result = generate_from_source_sql(
                    OdsRequest(indicator=indicator, hdw_sql=hdw_sql, options={}), source_sql_text
                )
                if source_result.ok:
                    candidates.append(source_result)
        except Exception:
            pass
    except Exception as exc:  # noqa: BLE001 - v2 must never break legacy generation
        print(f"  ⚠️ odsgen v2 不可用，保留 Legacy ODS：{exc}")
        return ods_sql
    if not candidates:
        reason = getattr(result, 'fallback_reason', '') if result else ''
        if reason:
            print(f"  ℹ️ odsgen v2 回退 Legacy：{reason}")
        return ods_sql
    best = min(candidates, key=lambda item: item.line_count)
    if mode == 'shadow':
        print(
            f"  ℹ️ odsgen v2 shadow：候选 {best.line_count} 行，"
            f"Legacy {len(ods_sql.splitlines())} 行（未替换）"
        )
        return ods_sql
    if best.line_count >= len(ods_sql.splitlines()):
        print(f"  ℹ️ odsgen v2 候选未更短（{best.line_count} 行），保留 Legacy")
        return ods_sql
    print(f"  ✅ odsgen v2 生成 ODS：{len(ods_sql.splitlines())} → {best.line_count} 行")
    return best.sql


def generate_single_indicator_four_end_sql(indicator, extract_logic, refresh_context=None):
    """生成单指标 ADS/DWS/HDW/ODS SQL，失败层留空并返回错误信息。"""
    layer_errors = {}
    layer_skips = {}
    ads_sql = None
    dws_sql = None
    dws_measure_expr = None
    hdw_sql = None
    hdw_measure_expr = None
    ods_sql = None

    supplement_flag = normalize_supplement_flag(indicator.get('是否补录类'))
    if indicator.get('is_supplement') or supplement_flag == '是':
        layer_skips.update(SUPPLEMENT_INDICATOR_SKIP_REASONS)
        return {
            'ads_sql': None,
            'dws_sql': None,
            'hdw_sql': None,
            'ods_sql': None,
            'layer_errors': layer_errors,
            'layer_skips': layer_skips,
        }

    try:
        ads_sql = generate_ads_sql(indicator, extract_logic)
        if ads_sql:
            ads_sql = optimize_generated_sql_performance('ADS', ads_sql)
    except Exception as e:
        layer_errors['ADS'] = str(e)

    if ads_sql and is_constant_indicator_without_downstream(indicator, extract_logic, ads_sql=ads_sql):
        layer_skips.update(CONSTANT_INDICATOR_SKIP_REASONS)
        return {
            'ads_sql': ads_sql,
            'dws_sql': None,
            'hdw_sql': None,
            'ods_sql': None,
            'layer_errors': layer_errors,
            'layer_skips': layer_skips,
        }

    try:
        dws_result = generate_dws_sql(indicator, extract_logic, ads_sql=ads_sql)
        if dws_result:
            dws_sql, dws_measure_expr = dws_result
            dws_sql = optimize_generated_sql_performance('DWS', dws_sql)
    except Exception as e:
        layer_errors['DWS'] = str(e)

    try:
        hdw_result = generate_hdw_sql(indicator, extract_logic, dws_measure_expr, dws_sql=dws_sql)
        if hdw_result:
            hdw_sql, hdw_measure_expr = hdw_result
            hdw_sql = optimize_generated_sql_performance('HDW', hdw_sql)
    except Exception as e:
        layer_errors['HDW'] = str(e)

    try:
        ods_sql = generate_ods_sql(
            indicator,
            extract_logic,
            hdw_measure_expr,
            hdw_sql=hdw_sql,
            refresh_context=refresh_context,
        )
        if ods_sql:
            ods_sql = optimize_generated_sql_performance('ODS', ods_sql)
            ods_sql = _maybe_apply_odsgen_v2(ods_sql, hdw_sql, indicator)
    except LayerGenerationSkip as skip:
        if skip.layer:
            layer_skips[skip.layer] = skip.message or str(skip)
    except Exception as e:
        layer_errors['ODS'] = str(e)

    result = {
        'ads_sql': ads_sql,
        'dws_sql': dws_sql,
        'hdw_sql': hdw_sql,
        'ods_sql': ods_sql,
        'layer_errors': layer_errors,
        'layer_skips': layer_skips,
    }
    result['layer_errors'] = infer_missing_layer_errors(indicator, extract_logic, result)
    return result


def infer_dws_table_for_indicator(indicator, extract_logic, dws_sql=None):
    """从 ADS source_sql 和已生成 DWS SQL 中确定指标使用的 DWS 表。"""
    direct_dws_table = find_direct_dws_table_from_custom_sql(indicator, extract_logic)
    if direct_dws_table:
        return direct_dws_table

    direct_dws_tables = (
        find_direct_dws_tables_from_generated_ads_sql(dws_sql, extract_logic)
        if dws_sql and is_direct_dws_reuse_generated_sql(dws_sql)
        else []
    )
    if not direct_dws_tables:
        direct_dws_tables = find_direct_dws_tables_from_indicator_sql(indicator, extract_logic)
    if direct_dws_tables:
        return direct_dws_tables[0]

    ads_table = indicator.get('fact_table') or find_ads_table_for_indicator(indicator)
    if not ads_table:
        return ''
    ads_mapping = extract_logic.get(str(ads_table).upper(), {})
    ads_source_sql = ads_mapping.get('source_sql', '')
    if not ads_source_sql:
        return ''
    ads_select_sql = extract_select_from_insert_target(ads_source_sql, ads_table)
    dws_table = extract_source_table_from_select(ads_select_sql)
    if not dws_table:
        resolved_select_sql, resolved_dws_table = resolve_dws_source_select(ads_select_sql)
        if resolved_select_sql:
            ads_select_sql = resolved_select_sql
            dws_table = resolved_dws_table
    if not dws_table:
        return ''
    dws_measure_expression = (
        extract_metric_expression_from_generated_layer_sql(dws_sql, 'DWS_VALUE')
        if dws_sql
        else ''
    )
    return choose_source_table_for_projected_expression(
        ads_select_sql,
        dws_measure_expression,
        dws_table,
    )


def infer_missing_layer_errors(indicator, extract_logic, result):
    """为返回空但未抛异常的层补充可写入状态表的失败原因。"""
    layer_errors = dict(result.get('layer_errors') or {})
    skipped_layers = set((result.get('layer_skips') or {}).keys())
    ads_table = indicator.get('fact_table') or find_ads_table_for_indicator(indicator)
    ads_mapping = extract_logic.get(str(ads_table).upper(), {}) if ads_table else {}
    ads_source_sql = ads_mapping.get('source_sql', '')

    if not result.get('ads_sql') and 'ADS' not in layer_errors and 'ADS' not in skipped_layers:
        if not ads_table:
            layer_errors['ADS'] = 'ADS 生成失败：指标未提供 ADS 表，无法生成四端脚本'
        elif not ads_source_sql:
            missing_reason = app_indicator_source_sql_missing_reason('ADS', ads_table)
            layer_errors['ADS'] = f'ADS 生成失败：ADS 表 {ads_table} 缺少 source_sql{missing_reason}，禁止猜测生成'
        else:
            layer_errors['ADS'] = 'ADS 生成失败：生成函数未返回 SQL，请查看生成日志'

    if result.get('ads_sql') and not result.get('dws_sql') and 'DWS' not in layer_errors and 'DWS' not in skipped_layers:
        if not ads_table:
            layer_errors['DWS'] = 'DWS 生成失败：指标未提供 ADS 表，无法确定 DWS 来源表'
        elif not ads_source_sql:
            missing_reason = app_indicator_source_sql_missing_reason('ADS', ads_table)
            layer_errors['DWS'] = f'DWS 生成失败：ADS 表 {ads_table} 缺少 source_sql{missing_reason}，无法确定 DWS 来源表'
        else:
            dws_table = infer_dws_table_for_indicator(indicator, extract_logic)
            if not dws_table:
                layer_errors['DWS'] = f'DWS 生成失败：ADS 表 {ads_table} source_sql 未明确 DWS 来源表'
            else:
                layer_errors['DWS'] = 'DWS 生成失败：生成函数未返回 SQL，请查看生成日志'

    dws_table = infer_dws_table_for_indicator(indicator, extract_logic, dws_sql=result.get('dws_sql'))
    dws_source_sql = extract_logic.get(str(dws_table).upper(), {}).get('source_sql', '') if dws_table else ''
    if result.get('dws_sql') and not result.get('hdw_sql') and 'HDW' not in layer_errors and 'HDW' not in skipped_layers:
        if not dws_table:
            layer_errors['HDW'] = 'HDW 生成失败：无法从 ADS source_sql 确定 DWS 来源表'
        elif not dws_source_sql:
            missing_reason = app_indicator_source_sql_missing_reason('DWS', dws_table)
            layer_errors['HDW'] = f'HDW 生成失败：DWS 表 {dws_table} 缺少 source_sql{missing_reason}，无法确定 HDW 来源表，禁止猜测生成'
        else:
            hdw_tables = extract_hdw_tables_from_source_sql(dws_source_sql, extract_logic, dws_table)
            if not hdw_tables:
                layer_errors['HDW'] = f'HDW 生成失败：DWS 表 {dws_table} source_sql 未识别出 HDW 来源表'
            else:
                layer_errors['HDW'] = 'HDW 生成失败：生成函数未返回 SQL，请查看生成日志'

    if (result.get('dws_sql') or result.get('hdw_sql')) and not result.get('ods_sql') and 'ODS' not in layer_errors and 'ODS' not in skipped_layers:
        if not dws_table:
            layer_errors['ODS'] = 'ODS 生成失败：无法从 ADS source_sql 确定 DWS 来源表'
        elif not dws_source_sql:
            layer_errors['ODS'] = f'ODS 生成失败：DWS 表 {dws_table} 缺少 source_sql，无法确定 HDW/ODS 来源表'
        else:
            hdw_tables = extract_hdw_tables_from_source_sql(dws_source_sql, extract_logic, dws_table)
            if not hdw_tables:
                layer_errors['ODS'] = f'ODS 生成失败：DWS 表 {dws_table} source_sql 未识别出 HDW 来源表'
            elif not result.get('hdw_sql'):
                layer_errors['ODS'] = 'ODS 生成失败：HDW 层 SQL 未生成，无法继续反推 ODS'
            else:
                layer_errors['ODS'] = 'ODS 生成失败：生成函数未返回 SQL，请查看生成日志'

    return layer_errors


def generate_atomic_indicator_sql_files(
    input_file,
    output_dir,
    db_config,
    extract_logic,
    sheet_name='原子指标清单',
    requested_caliber_codes=None,
):
    """从画布原子指标清单批量生成每个原子指标的四端 SQL Markdown 文件。"""
    indicators = load_atomic_indicators_from_excel(input_file, sheet_name=sheet_name)
    canvas_context = load_canvas_delivery_context(input_file)
    if canvas_context:
        if canvas_context.get('dependency_summary_applied'):
            indicators = canvas_context_atomic_indicators(canvas_context)
        else:
            canvas_context, rebuilt_indicators = rebuild_canvas_context_by_indicator_type(canvas_context, db_config)
            if rebuilt_indicators is not None:
                indicators = rebuilt_indicators
    requested_codes = normalize_requested_caliber_codes(requested_caliber_codes)
    if requested_codes:
        original_count = len(indicators)
        indicators = filter_atomic_indicators_by_requested_codes(indicators, requested_codes)
        missing_codes = [code for code in requested_codes if code.upper() not in {item.get('caliber_code', '').upper() for item in indicators}]
        print(f"  ✅ 当前页筛选指标数量：{len(indicators)}/{original_count}", flush=True)
        if missing_codes:
            print(f"  ⚠️  当前页指标未在输入清单中找到：{', '.join(missing_codes)}", flush=True)
        if not indicators:
            raise ValueError(f"当前页指标代码未在原子指标清单中找到：{', '.join(requested_codes)}")
    subset_mode = bool(requested_codes)
    canvas_memberships = canvas_context.get('memberships') if canvas_context else None
    if not canvas_context or subset_mode:
        os.makedirs(output_dir, exist_ok=True)
    summary_rows = []
    generation_by_code = {}
    total = len(indicators)
    preloaded_matches = {}
    refresh_context = create_source_sql_refresh_context()
    if canvas_context:
        definitions_by_code = canvas_context.get('db_definitions_by_code') or {}
        preloaded_matches = {
            indicator.get('caliber_code', ''): [definitions_by_code[indicator.get('caliber_code', '')]]
            for indicator in indicators
            if indicator.get('caliber_code', '') in definitions_by_code
        }
        missing_preload_codes = [
            indicator.get('caliber_code', '')
            for indicator in indicators
            if indicator.get('caliber_code', '') not in preloaded_matches
        ]
        if missing_preload_codes:
            preloaded_matches.update(load_indicator_calibers_by_codes(missing_preload_codes, db_config))

    for index, source_indicator in enumerate(indicators, 1):
        caliber_code = source_indicator.get('caliber_code', '')
        print(f"  [{index}/{total}] 生成原子指标四端 SQL：{caliber_code}", flush=True)
        if source_indicator.get('is_supplement'):
            if not canvas_context or subset_mode:
                remove_existing_atomic_sql_outputs(output_dir, caliber_code, canvas_memberships)
            row = {
                '指标代码': caliber_code,
                '指标名称': source_indicator.get('indicator_name', ''),
                '是否补录类': '是',
                '指标类型': display_indicator_type(source_indicator.get('indicator_type', '')),
                '输出文件': '',
                'ADS': '跳过',
                'DWS': '跳过',
                'HDW': '跳过',
                'ODS': '跳过',
                '错误信息': '补录指标，无需生成四端脚本',
            }
            summary_rows.append(row)
            generation_by_code[caliber_code] = {
                'indicator': {
                    'caliber_code': caliber_code,
                    'indicator_name': source_indicator.get('indicator_name', ''),
                    '是否补录类': '是',
                    'is_supplement': True,
                    'sql_middle': source_indicator.get('sql_middle', ''),
                },
                'source_indicator': source_indicator,
                'result': {},
                'summary_row': row,
            }
            continue

        matched = preloaded_matches.get(caliber_code)
        if matched is None:
            matched = load_indicator_caliber_definition(caliber_code, db_config)
        if not matched:
            row = {
                '指标代码': caliber_code,
                '指标名称': source_indicator.get('indicator_name', ''),
                '是否补录类': source_indicator.get('是否补录类', ''),
                '指标类型': display_indicator_type(source_indicator.get('indicator_type', '')),
                '输出文件': '',
                'ADS': '未生成',
                'DWS': '未生成',
                'HDW': '未生成',
                'ODS': '未生成',
                '错误信息': '未查到指标定义',
            }
            summary_rows.append(row)
            generation_by_code[caliber_code] = {
                'indicator': {
                    'caliber_code': caliber_code,
                    'indicator_name': source_indicator.get('indicator_name', ''),
                    '是否补录类': source_indicator.get('是否补录类', ''),
                    'sql_middle': source_indicator.get('sql_middle', ''),
                },
                'source_indicator': source_indicator,
                'result': {},
                'summary_row': row,
            }
            continue

        for indicator in matched:
            indicator_type = normalize_indicator_type(indicator.get('indicator_type', ''))
            if indicator.get('indicator_type_source') and not indicator_type:
                row = {
                    '指标代码': indicator.get('caliber_code', ''),
                    '指标名称': indicator.get('indicator_name', ''),
                    '是否补录类': indicator.get('是否补录类', source_indicator.get('是否补录类', '')),
                    '指标类型': '',
                    '输出文件': '',
                    'ADS': '未生成',
                    'DWS': '未生成',
                    'HDW': '未生成',
                    'ODS': '未生成',
                    '错误信息': 'getIndicatorCaliberDefinition 未返回 indicatorCaliberType，不能判定是否原子指标',
                }
                summary_rows.append(row)
                generation_by_code[indicator.get('caliber_code', '')] = {
                    'indicator': indicator,
                    'source_indicator': source_indicator,
                    'result': {},
                    'summary_row': row,
                }
                continue
            # 2612+：0=原子、1=派生均直接生成；只有 2=复合指标需要展开。
            if indicator_type == '2':
                if not canvas_context or subset_mode:
                    remove_existing_atomic_sql_outputs(output_dir, indicator['caliber_code'], canvas_memberships)
                indicator_type_label = display_indicator_type(indicator_type) or f"indicator_type={indicator_type}"
                row = {
                    '指标代码': indicator.get('caliber_code', ''),
                    '指标名称': indicator.get('indicator_name', ''),
                    '是否补录类': indicator.get('是否补录类', source_indicator.get('是否补录类', '')),
                    '指标类型': display_indicator_type(indicator_type),
                    '输出文件': '',
                    'ADS': '跳过',
                    'DWS': '跳过',
                    'HDW': '跳过',
                    'ODS': '跳过',
                    '错误信息': f"{indicator_type_label}，无需直接生成四端脚本；请展开原子指标生成",
                }
                summary_rows.append(row)
                generation_by_code[indicator.get('caliber_code', '')] = {
                    'indicator': indicator,
                    'source_indicator': source_indicator,
                    'result': {},
                    'summary_row': row,
                }
                continue
            supplement_flag = indicator.get('是否补录类') or source_indicator.get('是否补录类', '')
            if indicator.get('is_supplement') or supplement_flag == '是':
                if not canvas_context or subset_mode:
                    remove_existing_atomic_sql_outputs(output_dir, indicator['caliber_code'], canvas_memberships)
                row = {
                    '指标代码': indicator.get('caliber_code', ''),
                    '指标名称': indicator.get('indicator_name', ''),
                    '是否补录类': '是',
                    '输出文件': '',
                    'ADS': '跳过',
                    'DWS': '跳过',
                    'HDW': '跳过',
                    'ODS': '跳过',
                    '错误信息': '补录指标，无需生成四端脚本',
                }
                summary_rows.append(row)
                generation_by_code[indicator.get('caliber_code', '')] = {
                    'indicator': indicator,
                    'source_indicator': source_indicator,
                    'result': {},
                    'summary_row': row,
                }
                continue

            ensure_app_indicator_logic_for_indicator(
                indicator,
                extract_logic,
                config_path=(db_config or {}).get('app_indicator_config') or APP_INDICATOR_CONFIG_PATH,
                cache_path=resolve_app_indicator_extract_logic_cache(db_config),
                force_refresh=should_refresh_source_sql(db_config),
                refresh_context=refresh_context,
            )
            result = generate_single_indicator_four_end_sql(
                indicator,
                extract_logic,
                refresh_context=refresh_context,
            )
            output = build_four_end_sql_output(
                indicator,
                db_config.get('database', ''),
                ads_sql=result['ads_sql'],
                dws_sql=result['dws_sql'],
                hdw_sql=result['hdw_sql'],
                ods_sql=result['ods_sql'],
            )
            output_files = []
            if not canvas_context or subset_mode:
                output_files = build_atomic_sql_output_paths(
                    output_dir,
                    indicator['caliber_code'],
                    canvas_memberships,
                )
                for output_file in output_files:
                    os.makedirs(os.path.dirname(output_file), exist_ok=True)
                    with open(output_file, 'w', encoding='utf-8') as f:
                        f.write(output)

            layer_errors = infer_missing_layer_errors(indicator, extract_logic, result)
            layer_skips = result.get('layer_skips') or {}
            row = {
                '指标代码': indicator.get('caliber_code', ''),
                '指标名称': indicator.get('indicator_name', ''),
                '是否补录类': supplement_flag or '否',
                '指标类型': display_indicator_type(indicator_type),
                '输出文件': '\n'.join(output_files),
                'ADS': layer_status_from_result(result, 'ADS'),
                'DWS': layer_status_from_result(result, 'DWS'),
                'HDW': layer_status_from_result(result, 'HDW'),
                'ODS': layer_status_from_result(result, 'ODS'),
                '错误信息': format_layer_messages(layer_errors, layer_skips),
            }
            summary_rows.append(row)
            generation_by_code[indicator.get('caliber_code', '')] = {
                'indicator': indicator,
                'source_indicator': source_indicator,
                'result': result,
                'output': output,
                'summary_row': row,
            }

    if canvas_context and not subset_mode:
        output_paths_by_code = write_canvas_delivery_outputs(canvas_context, generation_by_code, summary_rows)
        for row in summary_rows:
            paths = output_paths_by_code.get(row.get('指标代码', ''), [])
            if paths:
                row['输出文件'] = '\n'.join(paths)

    return summary_rows


def save_atomic_sql_generation_summary(rows, output_file):
    """保存原子指标四端 SQL 批量生成状态。"""
    import pandas as pd

    output_dir = os.path.dirname(os.path.abspath(output_file))
    if output_dir:
        os.makedirs(output_dir, exist_ok=True)
    columns = ['指标代码', '指标名称', '是否补录类', '指标类型', '输出文件', 'ADS', 'DWS', 'HDW', 'ODS', '错误信息']
    pd.DataFrame(rows, columns=columns).to_excel(output_file, sheet_name='生成状态', index=False, engine='openpyxl')
    return output_file


def load_extract_logic(db_config=None):
    """通过本技能内置 appIndicator 表清单接口加载 ADS/DWS/DIM 抽取逻辑。"""
    print("正在加载 ADS/DWS/DIM 抽取逻辑...")
    db_config = db_config or {}
    config_path = (db_config or {}).get('app_indicator_config') or APP_INDICATOR_CONFIG_PATH
    cache_path = resolve_app_indicator_extract_logic_cache(db_config)
    refresh_cache = bool(db_config.get('refresh_extract_logic'))
    never_refresh = should_never_refresh_source_sql(db_config)

    try:
        if cache_path and not refresh_cache:
            cached_mappings = read_extract_logic_cache(cache_path)
            if cached_mappings:
                mappings = cached_mappings
                print(f"  ✅ 使用已解析抽取逻辑快照：{cache_path}")
            else:
                if never_refresh:
                    print("  ⏭️ 未找到可用抽取逻辑快照，已按“生成时永不刷新 source_sql”跳过实时解析")
                    mappings = []
                else:
                    print("  ⚠️  未找到可用抽取逻辑快照，改为实时解析 appIndicator")
                    mappings = fetch_app_indicator_extract_mappings(config_path=config_path)
                    write_extract_logic_cache(mappings, cache_path, config_path=config_path)
        else:
            print("  🔄 重新解析 appIndicator 抽取逻辑")
            mappings = fetch_app_indicator_extract_mappings(config_path=config_path)
            if cache_path:
                write_extract_logic_cache(mappings, cache_path, config_path=config_path)
    except Exception as e:
        print(f"  ❌ 从 appIndicator 加载抽取逻辑失败：{e}")
        if is_dv_token_expired_error(e):
            raise
        return {}

    extract_logic = build_extract_logic_index(mappings)
    print(f"  ✅ 加载到 {len(extract_logic)} 个表的抽取逻辑")
    return extract_logic


def build_extract_logic_index(mappings):
    """构建 target_table -> mapping 索引。"""
    extract_logic = {}
    for mapping in mappings or []:
        target_table = mapping.get('target_table')
        if target_table and is_usable_source_sql(mapping.get('source_sql')):
            extract_logic[str(target_table).upper()] = mapping
    return extract_logic


def load_cached_extract_logic_for_scoped_refresh(db_config=None):
    """刷新模式下只加载缓存作为基线，实际最新脚本按当前指标依赖链强制补取。"""
    print("正在加载 ADS/DWS/DIM 抽取逻辑...")
    db_config = db_config or {}
    cache_path = resolve_app_indicator_extract_logic_cache(db_config)
    mappings = read_extract_logic_cache(cache_path) if cache_path else []
    if mappings:
        print(f"  ✅ 使用已解析抽取逻辑快照作为基线：{cache_path}")
    else:
        print("  ⚠️  未找到可用抽取逻辑快照，改为按当前指标实际使用表名按需补取")
    extract_logic = build_extract_logic_index(mappings)
    print(f"  ✅ 基线加载到 {len(extract_logic)} 个表的抽取逻辑")
    return extract_logic


def read_extract_logic_cache(cache_path):
    """读取已解析的 appIndicator 抽取逻辑快照。"""
    if not cache_path or not os.path.exists(cache_path):
        return []
    try:
        with open(cache_path, 'r', encoding='utf-8') as f:
            data = json.load(f)
    except json.JSONDecodeError as e:
        print(f"  ⚠️  抽取逻辑快照 JSON 损坏，跳过缓存并按需刷新：{cache_path} ({e})")
        return []
    except OSError as e:
        print(f"  ⚠️  抽取逻辑快照读取失败，跳过缓存并按需刷新：{cache_path} ({e})")
        return []
    rows = data.get('mappings') if isinstance(data, dict) else data
    if not isinstance(rows, list):
        return []
    mappings = []
    for row in rows:
        if not isinstance(row, dict):
            continue
        source_sql = row.get('source_sql') or row.get('allDataSql') or row.get('all_data_sql') or ''
        source_sql = normalize_extract_source_sql(source_sql)
        target_table = row.get('target_table') or row.get('table_name') or ''
        line_flag = row.get('line_flag_name') or row.get('layer') or row.get('table_type') or ''
        if target_table and is_usable_source_sql(source_sql):
            mapping = build_extract_mapping(source_sql, target_table, line_flag)
            if row.get('source_sql_source'):
                mapping['source_sql_source'] = row.get('source_sql_source')
            mappings.append(mapping)
    return mappings


def load_extract_logic_for_atomic_sql_batch(db_config=None):
    """批量画布四端生成优先使用快照；无快照时按指标实际表名懒加载。"""
    db_config = db_config or {}
    cache_path = resolve_app_indicator_extract_logic_cache(db_config)
    if db_config.get('refresh_extract_logic'):
        return load_cached_extract_logic_for_scoped_refresh(db_config)
    if cache_path and read_extract_logic_cache(cache_path):
        return load_extract_logic(db_config)
    print("  ⚠️  未找到可用抽取逻辑快照，改为按指标实际使用表名按需补取")
    return {}


def write_extract_logic_cache(mappings, cache_path, config_path=None):
    """写出标准化抽取逻辑快照，供后续四端生成优先复用。"""
    if not cache_path:
        return None
    output_dir = os.path.dirname(os.path.abspath(cache_path))
    if output_dir:
        os.makedirs(output_dir, exist_ok=True)
    normalized_mappings = []
    layer_counts = defaultdict(int)
    for mapping in mappings or []:
        if not mapping or not mapping.get('target_table') or not is_usable_source_sql(mapping.get('source_sql')):
            continue
        line_flag = str(mapping.get('line_flag_name') or '').lower()
        normalized = {
            'target_table': str(mapping.get('target_table')).upper(),
            'line_flag_name': line_flag,
            'source_sql': normalize_extract_source_sql(mapping.get('source_sql') or ''),
            'field_mapping': mapping.get('field_mapping') or {},
        }
        if mapping.get('source_sql_source'):
            normalized['source_sql_source'] = mapping.get('source_sql_source')
        normalized_mappings.append(normalized)
        if line_flag:
            layer_counts[line_flag.upper()] += 1
    payload = {
        'generated_at': datetime.now().isoformat(timespec='seconds'),
        'source': 'bi-canvas-value-tool/query_table_lists',
        'config_path': config_path or APP_INDICATOR_CONFIG_PATH,
        'layer_counts': dict(sorted(layer_counts.items())),
        'mappings': normalized_mappings,
    }
    temp_path = f"{cache_path}.{os.getpid()}.tmp"
    try:
        with open(temp_path, 'w', encoding='utf-8') as f:
            json.dump(payload, f, ensure_ascii=False, indent=2)
            f.write('\n')
            f.flush()
            os.fsync(f.fileno())
        os.replace(temp_path, cache_path)
    finally:
        if os.path.exists(temp_path):
            try:
                os.remove(temp_path)
            except OSError:
                pass
    print(f"  ✅ 抽取逻辑快照已写入：{cache_path}")
    return cache_path


def upsert_extract_logic_cache(mapping, cache_path, config_path=None):
    """将单表补取结果合并回快照。"""
    if not cache_path or not mapping or not mapping.get('target_table') or not is_usable_source_sql(mapping.get('source_sql')):
        return None
    mappings_by_table = {item['target_table']: item for item in read_extract_logic_cache(cache_path)}
    mappings_by_table[mapping['target_table']] = mapping
    return write_extract_logic_cache(list(mappings_by_table.values()), cache_path, config_path=config_path)


def build_extract_mapping(all_data_sql, table_name, line_flag_name):
    """把表抽取逻辑文本转换为标准 mapping。"""
    all_data_sql = normalize_extract_source_sql(all_data_sql or '')
    mapping = {
        'target_table': (table_name or '').upper(),
        'source_sql': all_data_sql,
        'line_flag_name': line_flag_name or '',
        'field_mapping': {},
        'join_relations': []
    }

    select_match = re.search(r'SELECT\s+(.*?)\s+FROM', all_data_sql or '', re.IGNORECASE | re.DOTALL)
    if select_match:
        select_clause = select_match.group(1)
        fields = re.split(r',\s*(?![^()]*\))', select_clause)
        for field in fields:
            field = field.strip()
            if not field:
                continue
            if ' AS ' in field.upper():
                parts = re.split(r'\s+AS\s+', field, flags=re.IGNORECASE)
                source_expr = parts[0].strip()
                target_field = parts[1].strip()
            else:
                source_expr = field
                target_field = field.split('.')[-1] if '.' in field else field
            mapping['field_mapping'][target_field] = source_expr

    return mapping


def resolve_app_indicator_batch_token(config_path=None):
    """批量拉取抽取脚本前解析一次 token，避免每张表重复登录。"""
    args = argparse.Namespace(
        config=config_path or APP_INDICATOR_CONFIG_PATH,
        base_url=None,
        token=None,
        timeout=None,
        extra_json=None,
        extra_json_file=None,
        extra=[],
    )
    return app_indicator_table_fetcher.resolve_app_indicator_token(args)


def fetch_app_indicator_extract_mappings(
    config_path=None,
    layers=APP_INDICATOR_SOURCE_LAYERS,
    progress_callback=None,
    cancel_callback=None,
    token=None,
    on_mapping=None,
):
    """通过 appIndicator 表清单与单表启用节点获取 ADS/DWS/DIM allDataSql。

    批量场景只登录一次（token 复用）；单表登录/网络失败只记为该表失败，不再中断整批。
    """
    config_path = config_path or APP_INDICATOR_CONFIG_PATH
    normalized_layers = tuple(layer.upper() for layer in layers)
    layer_arg = ','.join(layer.lower() for layer in normalized_layers)
    list_args = argparse.Namespace(
        config=config_path,
        layers=layer_arg,
        base_url=None,
        token=None,
        timeout=None,
        extra_json=None,
        extra_json_file=None,
        extra=[],
    )
    resolved = app_indicator_table_fetcher.resolve_inputs(list_args)
    table_result = app_indicator_table_fetcher.fetch_table_lists(
        resolved['endpoints'],
        resolved['token'],
        payload=resolved.get('payload') or {},
        timeout=resolved.get('timeout'),
    )

    batch_token = token
    if batch_token is None:
        batch_token = resolved.get('token') or ''

    def refresh_token():
        """token 过期时重新登录一次；失败则继续用旧 token 并让单表失败。"""
        nonlocal batch_token
        try:
            batch_token = resolve_app_indicator_batch_token(config_path)
        except Exception as refresh_error:
            if progress_callback:
                progress_callback({
                    'status': 'warning',
                    'phase': 'token',
                    'message': f'重新登录失败，将按单表失败继续：{refresh_error}',
                })
        return batch_token

    mappings = []
    layer_counts = defaultdict(int)
    candidate_rows = [
        row for row in table_result.get('tables', [])
        if str(row.get('layer') or '').upper() in normalized_layers and str(row.get('table_name') or '').strip()
    ]
    total_tables = len(candidate_rows)
    if progress_callback:
        progress_callback({
            'status': 'running',
            'phase': 'table_list',
            'total': total_tables,
            'message': f'已获取 appIndicator 表清单，共 {total_tables} 个表',
        })
    for index, row in enumerate(candidate_rows, start=1):
        if cancel_callback and cancel_callback():
            raise RuntimeError('已取消 ODR 抽取脚本获取')
        layer = str(row.get('layer') or '').upper()
        table_name = str(row.get('table_name') or '').strip()
        if progress_callback:
            progress_callback({
                'status': 'running',
                'phase': 'table_logic',
                'index': index,
                'total': total_tables,
                'layer': layer,
                'table_name': table_name,
                'message': f'正在获取 ODR 抽取脚本 {index}/{total_tables}: {layer}.{table_name}',
            })
        child_args = argparse.Namespace(
            config=config_path,
            layer=layer.lower(),
            table_name=table_name,
            base_url=None,
            token=None,
            timeout=None,
        )
        logic_result = {}
        transient_error = None
        for attempt in (1, 2):
            try:
                child_inputs = app_indicator_table_fetcher.resolve_table_child_inputs(
                    child_args,
                    token=batch_token or None,
                )
                logic_result = app_indicator_table_fetcher.fetch_table_logic(
                    child_inputs['layer'],
                    child_inputs['table_name'],
                    child_inputs['endpoint'],
                    child_inputs['preview_endpoint'],
                    child_inputs['token'],
                    timeout=child_inputs['timeout'],
                )
                transient_error = None
                break
            except Exception as e:
                transient_error = e
                if attempt == 1 and is_dv_token_expired_error(e):
                    refresh_token()
                    continue
                break
        if transient_error is not None:
            if progress_callback:
                progress_callback({
                    'status': 'failed',
                    'phase': 'table_logic',
                    'index': index,
                    'total': total_tables,
                    'layer': layer,
                    'table_name': table_name,
                    'message': f'{layer}.{table_name} 抽取脚本获取失败：{transient_error}',
                })
            logic_result = {}
        source_sql = str((logic_result or {}).get('allDataSql') or '').strip()
        source_sql_source = 'previewChildItemSql'
        if not is_usable_source_sql(source_sql):
            source_sql, source_sql_source = extract_table_list_raw_source_sql(row.get('raw') or {})
        if not is_usable_source_sql(source_sql):
            if progress_callback and transient_error is None:
                progress_callback({
                    'status': 'skipped',
                    'phase': 'table_logic',
                    'index': index,
                    'total': total_tables,
                    'layer': layer,
                    'table_name': table_name,
                    'message': f'{layer}.{table_name} 未获取到可用 source_sql',
                })
            continue
        mapping = build_extract_mapping(source_sql, table_name, layer.lower())
        mapping['source_sql_source'] = source_sql_source
        mapping['node_names'] = list((logic_result or {}).get('node_names') or [])
        mappings.append(mapping)
        layer_counts[layer] += 1
        if on_mapping:
            on_mapping(mapping)
        if progress_callback:
            progress_callback({
                'status': 'success',
                'phase': 'table_logic',
                'index': index,
                'total': total_tables,
                'layer': layer,
                'table_name': table_name,
                'source_sql_source': source_sql_source,
                'message': f'已获取 {layer}.{table_name} 抽取脚本',
            })

    for layer in normalized_layers:
        print(f"  ✅ {layer} 启用抽取逻辑：{layer_counts[layer]} 个表")
    return mappings


def fetch_app_indicator_table_logic_mapping(layer, table_name, config_path=None, token=None):
    """按单表名称从 appIndicator 启用节点获取抽取逻辑 mapping。

    token 由批量任务统一传入时不再重复登录；单表调用保持原有行为。
    """
    layer = str(layer or '').strip().upper()
    table_name = str(table_name or '').strip()
    if not layer or not table_name:
        return None
    config_path = config_path or APP_INDICATOR_CONFIG_PATH
    child_args = argparse.Namespace(
        config=config_path,
        layer=layer.lower(),
        table_name=table_name,
        base_url=None,
        token=None,
        timeout=None,
    )
    child_inputs = app_indicator_table_fetcher.resolve_table_child_inputs(child_args, token=token or None)
    logic_result = app_indicator_table_fetcher.fetch_table_logic(
        child_inputs['layer'],
        child_inputs['table_name'],
        child_inputs['endpoint'],
        child_inputs['preview_endpoint'],
        child_inputs['token'],
        timeout=child_inputs['timeout'],
    )
    source_sql = str(logic_result.get('allDataSql') or '').strip()
    if not is_usable_source_sql(source_sql):
        return None
    mapping = build_extract_mapping(source_sql, table_name, layer.lower())
    mapping['node_names'] = list(logic_result.get('node_names') or [])
    return mapping


def ensure_app_indicator_table_logic(
    extract_logic,
    layer,
    table_name,
    config_path=None,
    cache_path=None,
    required=True,
    force_refresh=False,
    refresh_context=None,
):
    """确保指定 ADS/DWS/DIM 表有 source_sql；缺失时用单表接口补取。"""
    request_table_name = str(table_name or '').strip()
    table_upper = request_table_name.upper()
    if not table_upper:
        return False
    existing = extract_logic.get(table_upper, {})
    if not force_refresh and is_usable_source_sql(existing.get('source_sql')):
        return False
    if should_never_refresh_source_sql():
        print(f"  ⏭️ {layer} 表 {table_upper} 缺少 source_sql，已按“生成时永不刷新 source_sql”跳过自动补取")
        return False
    refresh_key = app_indicator_refresh_key(layer, table_upper)
    if refresh_context is not None:
        refreshed_tables = refresh_context_set(refresh_context, 'app_indicator_refreshed_tables')
        failed_tables = refresh_context_set(refresh_context, 'app_indicator_failed_tables')
        if refresh_key in refreshed_tables and is_usable_source_sql(existing.get('source_sql')):
            return False
        if refresh_key in failed_tables:
            return False
    try:
        mapping = fetch_app_indicator_table_logic_mapping(layer, request_table_name.lower(), config_path=config_path)
    except Exception as e:
        failure = str(e)
        print(f"  ⚠️  appIndicator 获取 {layer} 表 {table_upper} 抽取逻辑失败：{failure}")
        record_app_indicator_fetch_failure(layer, table_upper, failure, refresh_context=refresh_context)
        if refresh_context is not None:
            refresh_context_set(refresh_context, 'app_indicator_failed_tables').add(refresh_key)
        if required and is_dv_token_expired_error(e):
            raise
        return False
    if not mapping or not is_usable_source_sql(mapping.get('source_sql')):
        record_app_indicator_fetch_failure(
            layer,
            table_upper,
            'appIndicator 接口未返回可用 source_sql',
            refresh_context=refresh_context,
        )
        if refresh_context is not None:
            refresh_context_set(refresh_context, 'app_indicator_failed_tables').add(refresh_key)
        return False
    extract_logic[mapping['target_table']] = mapping
    if cache_path:
        upsert_extract_logic_cache(mapping, cache_path, config_path=config_path)
    if refresh_context is not None:
        refresh_context_set(refresh_context, 'app_indicator_refreshed_tables').add(refresh_key)
    clear_app_indicator_fetch_failure(layer, table_upper, refresh_context=refresh_context)
    action = "刷新" if force_refresh else "补取"
    print(f"  ✅ {action} {layer} 表 {mapping['target_table']} 抽取逻辑 ({len(mapping['source_sql'])} 字符)")
    return True


def ensure_app_indicator_logic_for_indicator(
    indicator,
    extract_logic,
    config_path=None,
    cache_path=None,
    force_refresh=False,
    refresh_context=None,
):
    """按当前指标实际使用的 ADS/DWS/DIM 表补齐 appIndicator 抽取逻辑。"""
    ads_table = indicator.get('fact_table') or find_ads_table_for_indicator(indicator)
    if not ads_table:
        return
    ensure_app_indicator_table_logic(
        extract_logic,
        'ADS',
        ads_table,
        config_path=config_path,
        cache_path=cache_path,
        force_refresh=force_refresh,
        refresh_context=refresh_context,
    )

    ads_mapping = extract_logic.get(str(ads_table).upper(), {})
    ads_source_sql = ads_mapping.get('source_sql', '')

    dws_tables = []
    for table in find_direct_dws_tables_from_indicator_sql(indicator, extract_logic):
        if table not in dws_tables:
            dws_tables.append(table)

    if ads_source_sql:
        ads_select_sql = extract_select_from_insert_target(ads_source_sql, ads_table)
        primary_dws_table = extract_source_table_from_select(ads_select_sql)
        if primary_dws_table and str(primary_dws_table).upper().startswith('DWS_'):
            dws_tables.append(str(primary_dws_table).upper())
        for table in extract_source_tables_from_sql(ads_select_sql or ads_source_sql):
            table_upper = str(table).upper()
            if table_upper.startswith('DWS_') and table_upper not in dws_tables:
                dws_tables.append(table_upper)

    if not dws_tables:
        return
    for dws_table in dws_tables:
        ensure_app_indicator_table_logic(
            extract_logic,
            'DWS',
            dws_table,
            config_path=config_path,
            cache_path=cache_path,
            force_refresh=force_refresh,
            refresh_context=refresh_context,
        )

    for dws_table in dws_tables:
        dws_mapping = extract_logic.get(str(dws_table).upper(), {})
        dws_source_sql = dws_mapping.get('source_sql', '')
        if not dws_source_sql:
            continue
        dim_tables = [
            table for table in extract_source_tables_from_sql(dws_source_sql)
            if str(table).upper().startswith('DIM_')
        ]
        for dim_table in dim_tables:
            ensure_app_indicator_table_logic(
                extract_logic,
                'DIM',
                dim_table,
                config_path=config_path,
                cache_path=cache_path,
                required=False,
                force_refresh=force_refresh,
                refresh_context=refresh_context,
            )


def generate_extract_standard_from_db(db_config):
    """通过 appIndicator 生成标准抽取逻辑快照。此命令仅用于显式导出。"""
    print("正在通过 appIndicator 生成抽取逻辑快照...")
    
    try:
        config_path = (db_config or {}).get('app_indicator_config') or APP_INDICATOR_CONFIG_PATH
        mappings = fetch_app_indicator_extract_mappings(config_path=config_path)
        if not mappings:
            return
        
        # 写入 JSON 文件
        with open(EXTRACT_STANDARD_JSON, 'w', encoding='utf-8') as f:
            json.dump(mappings, f, indent=2, ensure_ascii=False)
        
        print(f"  ✅ 成功生成 {len(mappings)} 个表的抽取逻辑")
        
    except Exception as e:
        print(f"  ❌ appIndicator 抽取逻辑导出失败：{e}")
        raise


def indicator_caliber_row_to_dict(row):
    """把 app_indicator_caliber 查询行转换为生成器内部指标结构。"""
    return {
        'caliber_code': row[0],
        'indicator_id': row[1],
        'indicator_name': row[2],
        'fact_table': row[3] if row[3] is not None else '',
        'sql_middle': row[4] if row[4] is not None else '',
        'current_period_sql': row[5] if row[5] is not None else '',
        'cal_expression': row[6] if row[6] is not None else '',
        'measure_expression': row[7] if row[7] is not None else '',
        'calculation_type': row[8] if len(row) > 8 else None,
        'is_supplement': is_supplement_value(row[9]) if len(row) > 9 else False,
        '是否补录类': normalize_supplement_flag(row[9]) if len(row) > 9 else '否',
        'fact_measure': row[10] if len(row) > 10 and row[10] is not None else '',
        'config_mode': row[11] if len(row) > 11 and row[11] is not None else '',
        'indicator_type': normalize_indicator_type(row[12]) if len(row) > 12 else '',
        'depend_indicator': row[13] if len(row) > 13 and row[13] is not None else '',
        'depend_index_json': row[14] if len(row) > 14 and row[14] is not None else '',
    }


def indicator_definition_db_select_sql(extra_condition, order_by=True):
    """生成通过 ODR PostgreSQL 查询 odr60 指标定义的 SQL。"""
    order_clause = "ORDER BY b.caliber_code" if order_by else ""
    type_column = "a.indicator_type" if quality_version_supports_app_indicator_type() else "c.indicator_caliber_type"
    return f"""
            SELECT CAST(b.caliber_code AS varchar) AS caliber_code,
                   CAST(b.indicator_id AS varchar) AS indicator_id,
                   CAST(b.indicator_name AS varchar) AS indicator_name,
                   CAST(b.fact_table AS varchar) AS fact_table,
                   CAST(b.sql_middle AS varchar) AS sql_middle,
                   CAST(b.current_period_sql AS varchar) AS current_period_sql,
                   CAST(b.cal_expression AS varchar) AS cal_expression,
                   CAST(b.measure_expression AS varchar) AS measure_expression,
                   b.calculation_type,
                   b.is_supplement,
                   CAST(b.fact_measure AS varchar) AS fact_measure,
                   b.config_mode,
                   {type_column} AS indicator_caliber_type,
                   CAST(b.depend_indicator AS varchar) AS depend_indicator,
                   CAST(b.depend_index_json AS varchar) AS depend_index_json
            FROM app_indicator a
            INNER JOIN app_indicator_caliber b
              ON a.indicator_id = b.indicator_id
            INNER JOIN app_indicator_caliber_define c
              ON c.indicator_id = b.indicator_id
             AND b.caliber_code = c.caliber_code
            WHERE a.is_del = 0
              AND a.is_enable = 0
              AND b.is_del = 0
              AND b.is_enable = 0
              AND c.is_del = 0
              AND c.is_enable = 0
              AND {extra_condition}
            {order_clause}
            """


def load_indicator_calibers_by_codes_from_db(caliber_codes, db_config, chunk_size=80):
    """按一组精确原子指标代码批量查询指标口径定义。"""
    exact_codes = []
    for code in caliber_codes or []:
        code = normalize_excel_cell(code)
        if not code or code in exact_codes or '_' not in code:
            continue
        validate_caliber_code(code)
        exact_codes.append(code)
    if not exact_codes:
        return {}

    result = defaultdict(list)
    conn = None
    cursor = None
    try:
        conn = connect_metadata_db(db_config)
        cursor = conn.cursor()
        for start in range(0, len(exact_codes), chunk_size):
            chunk = exact_codes[start:start + chunk_size]
            placeholders = ','.join(['%s'] * len(chunk))
            sql = indicator_definition_db_select_sql(f"UPPER(b.caliber_code) IN ({placeholders})")
            last_error = None
            rows = []
            for attempt in range(1, 4):
                try:
                    cursor.execute(sql, tuple(chunk))
                    rows = cursor.fetchall()
                    last_error = None
                    break
                except Exception as e:
                    last_error = e
                    if is_dv_token_expired_error(e):
                        raise
                    if cursor is not None:
                        try:
                            cursor.close()
                        except Exception:
                            pass
                    if conn is not None:
                        try:
                            conn.close()
                        except Exception:
                            pass
                    if attempt >= 3:
                        break
                    time.sleep(attempt)
                    conn = connect_metadata_db(db_config)
                    cursor = conn.cursor()
            if last_error is not None:
                print(f"  批量查询指标分片失败，跳过 {len(chunk)} 个代码: {last_error}")
                continue
            for row in rows:
                indicator = indicator_caliber_row_to_dict(row)
                result[indicator['caliber_code']].append(indicator)
        return dict(result)
    except ValueError:
        raise
    except Exception as e:
        if is_dv_token_expired_error(e):
            raise RuntimeError(
                "token已经过期。请更新最新的 DV API token：设置 DV_API_TOKEN，"
                "或更新当前工具脚本来源配置中的 DV 登录配置后重新运行。"
            ) from e
        print(f"  批量查询指标时发生错误: {e}")
        return {}
    finally:
        if cursor is not None:
            cursor.close()
        if conn is not None:
            conn.close()


def load_indicator_caliber_from_db(caliber_code, db_config):
    """从数据库查询指标口径信息，支持模式匹配
    如果caliber_code不包含下划线(_)，则自动搜索匹配'caliber_code_%'的所有指标
    返回匹配的指标列表，每个指标是一个字典
    
    性能说明：
    • 精确匹配使用等号(=)查询，利用数据库索引
    • 模式匹配使用LIKE操作符，假设caliber_code字段有索引以保持性能
    • 输入验证确保指标代码格式安全，防止SQL注入
    """
    # 验证指标代码格式
    validate_caliber_code(caliber_code)
    
    try:
        conn = connect_metadata_db(db_config)
        cursor = conn.cursor()
        
        # 检查输入是否包含下划线
        if '_' in caliber_code:
            # 精确匹配（不区分大小写）
            sql = indicator_definition_db_select_sql("UPPER(b.caliber_code) = UPPER(%s)", order_by=False)
            cursor.execute(sql, (caliber_code,))
        else:
            # 模式匹配：查找所有以caliber_code_开头的指标（不区分大小写）
            pattern = f"{caliber_code}_%"
            sql = indicator_definition_db_select_sql("UPPER(b.caliber_code) LIKE UPPER(%s)")
            cursor.execute(sql, (pattern,))
        
        rows = cursor.fetchall()
        indicators = []
        for row in rows:
            indicators.append(indicator_caliber_row_to_dict(row))
        
        cursor.close()
        conn.close()
        return indicators
        
    except ValueError:
        # 验证错误，重新抛出
        raise
    except Exception as e:
        if is_dv_token_expired_error(e):
            raise RuntimeError(
                "token已经过期。请更新最新的 DV API token：设置 DV_API_TOKEN，"
                "或更新当前工具脚本来源配置中的 DV 登录配置后重新运行。"
            ) from e
        print(f"  查询指标时发生错误: {e}")
        return []


def export_indicators_from_db(db_config, output_file=None):
    """从数据库导出指标清单为JSON格式"""
    print("正在从数据库查询指标清单...")
    
    try:
        conn = connect_metadata_db(db_config)
        cursor = conn.cursor()
        
        # 执行用户提供的 SQL 查询，添加 odr60 schema 前缀
        sql = """
        SELECT b.caliber_code as "指标口径代码",
               caliber_name as "指标口径名称",
               CASE is_supplement WHEN 0 THEN '非补录' WHEN 1 THEN '补录' ELSE '' END as "是否补录",
               fact_table as "事实表名称",
               fact_measure as "度量值",
               dimension as "分析维度",
               sql_middle as "计算sql",
               b.calculation_type as "计算类型"
        FROM odr60.app_indicator a, odr60.app_indicator_caliber b
        WHERE a.indicator_id = b.indicator_id
          AND a.is_enable = 0
          AND a.is_del = 0
          AND b.is_enable = 0
          AND b.is_del = 0
          -- AND indicator_type = 0
          -- 移除 is_supplement = 0 条件，包含所有指标（补录和非补录）
        """
        
        cursor.execute(sql)
        rows = cursor.fetchall()
        
        if not rows:
            print("  ⚠️  未找到指标数据")
            return
        
        # 获取列名
        column_names = [desc[0] for desc in cursor.description]
        
        # 转换为字典列表
        indicators = []
        for row in rows:
            indicator = {}
            for i, col_name in enumerate(column_names):
                indicator[col_name] = row[i]
            indicators.append(indicator)
        
        # 确定输出文件路径
        if output_file is None:
            output_file = INDICATORS_LIST_JSON
        
        # 写入 JSON 文件
        with open(output_file, 'w', encoding='utf-8') as f:
            json.dump(indicators, f, indent=2, ensure_ascii=False, default=str)
        
        print(f"  ✅ 成功导出 {len(indicators)} 个指标到：{output_file}")
        
    except Exception as e:
        print(f"  ❌ 数据库连接或查询失败：{e}")
        raise
    finally:
        if 'cursor' in locals():
            cursor.close()
        if 'conn' in locals():
            conn.close()


def generate_ads_sql(caliber_info, extract_logic):
    """生成 ADS 层 SQL - 使用 sql_middle 原始口径。"""
    fact_table = caliber_info.get('fact_table', '')
    sql_middle = (caliber_info.get('sql_middle') or '').strip()

    if not sql_middle:
        raise ValueError(
            f"指标未配置错误：指标 {caliber_info.get('caliber_code')} 未配置计算逻辑，无法生成 ADS 层 SQL"
        )

    sql_middle = keep_ads_metric_select_columns(sql_middle)
    if is_calculation_type_zero(caliber_info):
        sql_middle = wrap_molecule_value_with_count_distinct(sql_middle)
    sql_middle = strip_increment_placeholder_conditions(sql_middle)
    sql_middle = strip_query_scope_placeholder_conditions(sql_middle)
    sql_middle = strip_ads_query_scope_group_by(sql_middle)

    table_name = fact_table or '无事实表，使用 sql_middle 原始口径'
    sql = f"""-- ===== ADS 层计算 SQL =====
-- 指标：{caliber_info.get('caliber_code')} ({caliber_info.get('indicator_name')})
-- 表名：{table_name}
-- 生成方式：使用 sql_middle 原始口径

{sql_middle.rstrip(';')};
"""
    sql = resolve_public_caliber_placeholders(
        sql,
        db_config=CURRENT_DB_CONFIG,
        context_label='ADS',
    )
    validate_generated_sql_syntax_quality(sql, 'ADS')
    return sql


def find_direct_dws_table_from_custom_sql(caliber_info, extract_logic):
    """无 ADS 事实表的自定义 SQL 若直接读取 DWS 表，返回该 DWS 表名。"""
    if caliber_info.get('fact_table'):
        return ''

    sql_middle = (caliber_info.get('sql_middle') or '').strip()
    if not sql_middle:
        return ''

    first_source_table = extract_source_table_from_select(sql_middle)

    source_tables = extract_source_tables_from_sql(sql_middle)
    dws_tables = filter_tables_by_layer(source_tables, extract_logic, 'dws', ('DWS_',))
    if first_source_table in dws_tables or first_source_table.startswith('DWS_'):
        return first_source_table
    if not first_source_table and len(dws_tables) == 1:
        return dws_tables[0]
    return ''


def find_direct_dws_tables_from_generated_ads_sql(ads_sql, extract_logic):
    """已生成 ADS 计算 SQL 若直接读取 DWS 表，返回这些 DWS 来源表。"""
    ads_body = extract_generated_layer_sql_body(ads_sql)
    if not ads_body:
        return []
    source_tables = extract_source_tables_from_sql(ads_body)
    return filter_tables_by_layer(source_tables, extract_logic, 'dws', ('DWS_',))


def find_direct_dws_tables_from_indicator_sql(caliber_info, extract_logic):
    """指标原始口径 SQL 若直接读取 DWS 表，返回这些 DWS 来源表。"""
    sql_middle = (
        caliber_info.get('sql_middle')
        or caliber_info.get('指标计算sql（sql_middle）')
        or ''
    )
    return find_direct_dws_tables_from_generated_ads_sql(sql_middle, extract_logic)


def is_direct_dws_reuse_generated_sql(layer_sql):
    """判断已生成 DWS SQL 是否为直接复用 ADS/原始口径 SQL 的 DWS 查询。"""
    text = str(layer_sql or '')
    return '直接来源 DWS' in text and '复用 ADS 层计算 SQL' in text


def extract_generated_layer_sql_body(layer_sql):
    """提取已生成层 SQL 中注释头之后的实际执行 SQL。"""
    sql_text = (layer_sql or '').strip()
    if not sql_text:
        return ''
    if not sql_text.lstrip().startswith('-- ====='):
        return sql_text
    parts = sql_text.split('\n\n', 1)
    return parts[1].strip() if len(parts) > 1 else ''


def generate_dws_sql(caliber_info, extract_logic, ads_sql=None):
    """生成 DWS 层 SQL：只允许从已生成 ADS SQL 和 ADS source_sql 确定投影。"""
    ads_table = caliber_info.get('fact_table', '')

    if not ads_table:
        direct_dws_table = find_direct_dws_table_from_custom_sql(caliber_info, extract_logic)
        if direct_dws_table:
            ads_calculation_sql = ads_sql or generate_ads_sql(caliber_info, extract_logic)
            dws_body = extract_generated_layer_sql_body(ads_calculation_sql)
            sql = f"""-- ===== DWS 层计算 SQL =====
-- 指标：{caliber_info.get('caliber_code')} ({caliber_info.get('indicator_name')})
-- 表名：{direct_dws_table}
-- 生成方式：自定义 SQL 直接来源 DWS，复用 ADS 层计算 SQL

{dws_body.rstrip(';')};
"""
            sql = resolve_public_caliber_placeholders(
                sql,
                db_config=CURRENT_DB_CONFIG,
                context_label='DWS',
            )
            validate_generated_sql_syntax_quality(sql, 'DWS')
            return sql, None
        return None, None
    
    metric_expression = None
    projected_metric_expression = None
    ads_calculation_sql = ads_sql or generate_ads_sql(caliber_info, extract_logic) or caliber_info.get('sql_middle', '')
    
    # 1. 从已生成 ADS SQL 提取指标值表达式，再向 DWS 表投影。
    if ads_calculation_sql:
        print(f"  📝 从已生成 ADS SQL 提取度量表达式 ({len(ads_calculation_sql)} 字符)")
        metric_expression = extract_metric_expression_from_generated_layer_sql(
            ads_calculation_sql,
            'MOLECULE_VALUE',
        )
        metric_expression = expand_unqualified_aliases_from_layer_sql(
            metric_expression,
            ads_calculation_sql,
        )

    if not metric_expression:
        raise ValueError(
            f"DWS 生成失败：无法从已生成 ADS SQL 提取指标值表达式，禁止猜测生成"
        )

    direct_dws_tables = find_direct_dws_tables_from_generated_ads_sql(
        ads_calculation_sql,
        extract_logic,
    )
    if direct_dws_tables:
        dws_body = extract_generated_layer_sql_body(ads_calculation_sql)
        sql = f"""-- ===== DWS 层计算 SQL =====
-- 指标：{caliber_info.get('caliber_code')} ({caliber_info.get('indicator_name')})
-- 表名：{', '.join(direct_dws_tables)}
-- 生成方式：ADS 层计算 SQL 直接来源 DWS 表，复用 ADS 层计算 SQL

{dws_body.rstrip(';')};
"""
        sql = resolve_public_caliber_placeholders(
            sql,
            db_config=CURRENT_DB_CONFIG,
            context_label='DWS',
        )
        validate_generated_sql_syntax_quality(sql, 'DWS')
        return sql, None
    
    # 2. 从抽取逻辑中查找 ADS 表的 source_sql（创建逻辑）
    ads_mapping = extract_logic.get(ads_table.upper(), {})
    ads_source_sql = ads_mapping.get('source_sql', '')
    if not ads_source_sql:
        missing_reason = app_indicator_source_sql_missing_reason('ADS', ads_table)
        raise ValueError(
            f"DWS 生成失败：ADS 表 {ads_table} 缺少 source_sql{missing_reason}，"
            "无法确定 DWS 来源表，禁止猜测生成"
        )
    
    print(f"  📝 从 ADS 表 {ads_table} 的 source_sql 提取 DWS 层计算逻辑 ({len(ads_source_sql)} 字符)")
    ads_select_sql = extract_select_from_insert_target(ads_source_sql, ads_table)
    dws_table = extract_source_table_from_select(ads_select_sql)
    if not dws_table:
        resolved_select_sql, resolved_dws_table = resolve_dws_source_select(ads_select_sql)
        if resolved_select_sql:
            ads_select_sql = resolved_select_sql
            dws_table = resolved_dws_table
            print(f"  ℹ️  ADS 顶层 FROM 为派生表，已下钻到 DWS 来源 SELECT: {dws_table}")
    if not dws_table:
        raise ValueError(
            f"DWS 生成失败：ADS 表 {ads_table} source_sql 中未明确 DWS 来源表，禁止按表名猜测生成"
        )

    print(f"  ✅ DWS 表名: {dws_table}")
    dws_source_alias = extract_source_table_alias_from_select(ads_select_sql, dws_table) or dws_table
    ads_target_columns = extract_insert_target_columns(ads_source_sql, ads_table)
    time_filter_expression = DWS_TIME_FILTER_EXPRESSION_RULES.get(str(ads_table or '').upper())
    time_field_ref = extract_time_field_ref_from_ads_select(
        ads_select_sql,
        dws_source_alias,
        ads_target_columns,
    )
    if not time_field_ref and not time_filter_expression:
        raise ValueError(
            f"DWS 时间字段生成失败：ADS 表 {ads_table} source_sql 未明确 TIME_KEY 来源字段，禁止默认 settled_at/CREATED_AT"
        )
    if time_field_ref:
        time_qualifier, time_field = time_field_ref
    else:
        # 已配置显式时间过滤表达式，不需要再解析单个来源字段。
        time_qualifier, time_field = dws_source_alias, ''

    ads_calc_alias = extract_primary_table_alias_from_calculation_sql(ads_calculation_sql, ads_table) or ads_table
    mapped_metric_expression, mapped_by_rule = map_dws_measure_fields(ads_table, metric_expression)
    if mapped_by_rule:
        # 显式规则已把 ADS 度量字段翻译成 DWS 基表表达式，跳过对 ADS source_sql 的自动追溯。
        metric_expression = mapped_metric_expression
        projected_metric_expression = mapped_metric_expression
    else:
        unprojected_fields = unprojected_unqualified_expression_fields(
            metric_expression,
            ads_table,
            ads_source_sql,
        )
        if unprojected_fields:
            raise ValueError(
                f"DWS 度量表达式字段映射失败：ADS 表达式字段 {', '.join(unprojected_fields)} "
                f"未在 {ads_table} source_sql 输出字段中找到，请补充字段映射，禁止猜测生成。"
                f"表达式：{metric_expression}"
            )
        projected_metric_expression = project_expression_through_extract_sql(
            metric_expression,
            ads_table,
            ads_source_sql,
            upstream_alias=ads_calc_alias,
        )
        if (
            not projected_metric_expression
            or expression_has_qualifier(projected_metric_expression, ads_table)
            or expression_has_qualifier(projected_metric_expression, ads_calc_alias)
        ):
            raise ValueError(
                f"DWS 度量表达式字段映射失败：ADS 表达式未能完整投影到 DWS 字段，"
                f"请补充 {ads_table} source_sql 字段映射，禁止猜测生成。表达式：{metric_expression}"
            )

    if unwrap_single_sum_expression(metric_expression) and not unwrap_single_sum_expression(projected_metric_expression):
        aggregate_name, _aggregate_body = unwrap_single_aggregate_expression(projected_metric_expression)
        if aggregate_name:
            projected_metric_expression = f"SUM({strip_balanced_outer_parentheses(projected_metric_expression)})"

    measure_expression = unwrap_single_sum_expression(projected_metric_expression) or projected_metric_expression
    measure_expression = simplify_metric_case_conditions(measure_expression)
    projected_metric_expression = simplify_metric_case_conditions(projected_metric_expression)
    print(f"  ✅ 从 ADS 计算 SQL 投影 DWS 表达式: {measure_expression[:100]}...")

    dws_alias = dws_table
    projected_select_expression = strip_balanced_outer_parentheses(projected_metric_expression)
    if is_single_count_distinct_expression(measure_expression):
        projected_select_expression = measure_expression
    dws_query = render_metric_sql_from_source_select(
        ads_select_sql,
        projected_select_expression,
        'DWS_VALUE',
        strip_grouping=True,
        strip_query_scope_filters=True,
    )
    if not dws_query:
        raise ValueError(
            f"DWS 生成失败：无法从 ADS 表 {ads_table} source_sql 明确复用 DWS 来源 SELECT/FROM/JOIN，禁止猜测生成"
        )
    dws_query = strip_top_level_where_conditions(
        dws_query,
        lambda condition: is_runtime_snapshot_time_equality(
            condition,
            dws_alias,
            time_field,
        ),
    )
    projected_filter_conditions = project_generated_layer_where_conditions(
        ads_calculation_sql,
        ads_table,
        ads_source_sql,
        upstream_alias=ads_calc_alias,
        extract_logic=extract_logic,
        skip_query_time_filters=True,
        context_label='DWS',
    )
    dws_source_sql_for_validation = (extract_logic.get(dws_table.upper(), {}) or {}).get('source_sql', '')
    missing_dws_filter_fields = missing_projected_source_output_fields(
        projected_filter_conditions,
        dws_table,
        dws_source_sql_for_validation,
        source_alias=dws_alias,
    )
    if missing_dws_filter_fields:
        raise ValueError(
            f"DWS 过滤条件字段映射失败：ADS WHERE 条件已投影到 {dws_table} 字段 "
            f"{', '.join(missing_dws_filter_fields)}，但 {dws_table} source_sql 未输出字段 "
            f"{', '.join(missing_dws_filter_fields)}，HDW层不可追溯，禁止生成会在 HDW 断链的 DWS SQL。"
        )
    if find_metric_row_inner_select_span(dws_query):
        dws_query = append_metric_row_inner_projected_filter_conditions(
            dws_query,
            projected_filter_conditions,
            target_layer='DWS',
            source_layer='ADS',
        )
    else:
        dws_query = append_projected_filter_conditions(
            dws_query,
            projected_filter_conditions,
            target_layer='DWS',
            source_layer='ADS',
        )
    # 渲染后的 DWS 查询顶层别名已归一成表名，时间过滤表达式也按表名渲染。
    time_filter_alias = dws_alias
    if not time_filter_expression and time_qualifier and time_qualifier.upper() != (dws_source_alias or '').upper():
        ads_alias_to_table, _ads_table_to_alias = extract_table_alias_map(ads_select_sql)
        time_filter_alias = ads_alias_to_table.get(time_qualifier.upper(), time_qualifier)
    if time_filter_expression:
        time_filter_condition = (
            f"{time_filter_expression.format(alias=time_filter_alias)} BETWEEN @kssj AND @jssj"
        )
    else:
        time_filter_condition = f'{time_filter_alias}.{time_field} BETWEEN @kssj AND @jssj'
    if find_metric_row_inner_select_span(dws_query):
        dws_query = append_metric_row_inner_filter_condition(dws_query, time_filter_condition)
    else:
        dws_query = append_sql_filter_condition(dws_query, time_filter_condition)
    
    # 生成 SQL
    sql = f"""-- ===== DWS 层计算 SQL =====
-- 指标：{caliber_info.get('caliber_code')} ({caliber_info.get('indicator_name')})
-- 表名：{dws_table}
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

{dws_query}
"""
    sql = resolve_public_caliber_placeholders(
        sql,
        db_config=CURRENT_DB_CONFIG,
        context_label='DWS',
    )
    validate_generated_sql_syntax_quality(sql, 'DWS')
    return sql, measure_expression


def build_hdw_query_from_primary_dws_join_source(
    dws_sql,
    primary_dws_table,
    primary_dws_source_sql,
    primary_dws_calc_alias,
    dws_measure_expression,
    extract_logic,
):
    """复用主 DWS 抽取链路生成 HDW 查询，处理度量来自 JOIN 表而过滤来自主表的场景。"""
    if not dws_sql or not primary_dws_table or not primary_dws_source_sql or not dws_measure_expression:
        return ''

    source_select = extract_select_from_insert_target(primary_dws_source_sql, primary_dws_table)
    if not source_select:
        return ''

    inlined_select = inline_temp_sources_as_derived_tables(primary_dws_source_sql, source_select)
    if not inlined_select or select_uses_temp_sources(inlined_select):
        # 部分历史缓存会把同一作业的新旧两版脚本顺序拼接，导致临时表目标
        # 无法建立唯一投影。只按该 source_sql 内同名目标最后一次完整投影
        # 重试，仍不跨文件或根据表名猜测来源。
        inlined_select = inline_temp_sources_as_derived_tables(
            primary_dws_source_sql,
            source_select,
            projection_by_target=build_latest_projection_map_by_target(primary_dws_source_sql),
        )
    if not inlined_select or select_uses_temp_sources(inlined_select):
        return ''

    fallback_measure_expression = project_expression_through_extract_sql(
        dws_measure_expression,
        primary_dws_table,
        primary_dws_source_sql,
        upstream_alias=primary_dws_calc_alias,
        expand_temp_projections=False,
    )
    fallback_measure_expression = rewrite_projected_temp_table_refs_to_alias(
        fallback_measure_expression,
        source_select,
        inlined_select,
    )
    fallback_measure_expression = simplify_metric_case_conditions(fallback_measure_expression)
    fallback_measure_expression = project_dimension_key_expression_through_extract_sql(
        fallback_measure_expression,
        primary_dws_table,
        primary_dws_source_sql,
    )
    fallback_measure_expression = rewrite_base_table_refs_to_top_derived_alias_scope(
        fallback_measure_expression,
        inlined_select,
    )
    fallback_measure_expression = simplify_metric_case_conditions(fallback_measure_expression)
    fallback_measure_expression = simplify_redundant_expression_parentheses(fallback_measure_expression)
    if not fallback_measure_expression:
        return ''

    inlined_select = drop_unused_dimension_left_joins_for_projected_expression(
        inlined_select,
        fallback_measure_expression,
    )
    inlined_select = rewrite_projected_dimension_joins_to_hdw_sources(
        inlined_select,
        fallback_measure_expression,
        extract_logic,
    )
    layer_select_sql = extract_select_from_source_sql(strip_sql_line_comments(dws_sql or ''))
    output_fields = set(extract_select_expression_map_from_select(inlined_select).keys())
    output_alias = first_top_level_source_alias(inlined_select) or single_top_level_source_alias(inlined_select)
    measure_qualifiers = set(extract_expression_qualifiers(fallback_measure_expression))
    measure_uses_projected_dimension_join = any(
        qualifier.startswith('DIM_')
        for qualifier in measure_qualifiers
    )
    projected_filter_conditions = None
    if not measure_uses_projected_dimension_join:
        projected_filter_conditions = project_generated_layer_where_conditions_to_output_fields(
            dws_sql,
            primary_dws_table,
            upstream_alias=primary_dws_calc_alias,
            output_fields=output_fields,
            output_alias=output_alias,
        )
    if projected_filter_conditions is None:
        projected_filter_conditions = project_generated_layer_where_conditions(
            dws_sql,
            primary_dws_table,
            primary_dws_source_sql,
            upstream_alias=primary_dws_calc_alias,
            extract_logic=extract_logic,
            expand_temp_projections=True,
            context_label='HDW',
        )
    if projected_filter_conditions:
        projected_filter_conditions = [
            rewrite_base_table_refs_to_top_derived_alias_scope(
                rewrite_projected_temp_table_refs_to_alias(condition, source_select, inlined_select),
                inlined_select,
            )
            for condition in projected_filter_conditions
        ]
    projected_regular_joins = build_projected_regular_dws_join_clauses(
        layer_select_sql,
        primary_dws_table,
        primary_dws_source_sql,
        primary_dws_calc_alias,
        source_select,
        inlined_select,
        fallback_measure_expression,
        extract_logic,
    )
    trim_expression = ' AND '.join(
        [
            fallback_measure_expression,
            *(projected_filter_conditions or []),
            *(join['sql'] for join in projected_regular_joins),
        ]
    )
    pre_trim_inlined_select = inlined_select
    derived_join_aliases = extract_top_level_derived_aliases(inlined_select) - {output_alias.upper()}
    derived_join_probe = build_main_probe_expression_for_derived_join_context(
        inlined_select,
        derived_join_aliases,
        {output_alias},
    )
    required_output_fields = ordered_unique_upper([
        *extract_required_fields_for_derived_alias(trim_expression, output_alias),
        *extract_required_fields_for_derived_alias(derived_join_probe, output_alias),
    ])
    inlined_select = trim_top_level_derived_source_select_outputs(
        inlined_select,
        output_alias,
        required_output_fields,
    )
    # 裁剪宽表输出后，仍需保留后续投影 JOIN/WHERE 引用的派生表字段。
    # 例如字典维表 JOIN 会继续引用 T.DRGS_TYPE_NO 等自然键；这些字段
    # 如果只存在于内层真实来源，需在渲染最终 HDW SQL 前补回 T 的输出。
    inlined_select = repair_missing_derived_select_output_aliases(inlined_select)
    trimmed_inlined_select = (
        canonicalize_source_select_for_match(inlined_select)
        != canonicalize_source_select_for_match(pre_trim_inlined_select)
    )
    visible_qualifiers = query_visible_qualifiers(inlined_select)
    visible_qualifiers.update(join['alias'] for join in projected_regular_joins)
    if measure_qualifiers and not measure_qualifiers.issubset(visible_qualifiers):
        return ''

    hdw_query = render_metric_sql_from_source_select(
        inlined_select,
        fallback_measure_expression,
        'HDW_VALUE',
        strip_grouping=True,
        strip_query_scope_filters=True,
    )
    if not hdw_query or select_uses_temp_sources(hdw_query):
        return ''
    for join in projected_regular_joins:
        hdw_query = insert_join_clause_before_where(hdw_query, join['sql'])
    hdw_query = append_projected_filter_conditions(
        hdw_query,
        projected_filter_conditions,
        target_layer='HDW',
        source_layer='DWS',
    )
    hdw_query = optimize_generated_sql_performance('HDW', hdw_query)
    if (
        trimmed_inlined_select
        and is_pure_row_count_metric_expression(fallback_measure_expression)
        and 'SQL性能优化：纯计数 HDW 脚本裁剪 DWS 落表未引用输出字段' not in hdw_query
    ):
        hdw_query = (
            "-- SQL性能优化：纯计数 HDW 脚本裁剪 DWS 落表未引用输出字段和未使用 LEFT JOIN\n\n"
            f"{hdw_query}"
        )
    hdw_query = repair_missing_derived_select_output_aliases(hdw_query)
    hdw_query = rewrite_hdw_dim_time_snapshot_cross_join(hdw_query)
    validate_generated_sql_syntax_quality(hdw_query, 'HDW')
    return hdw_query


def extract_metric_row_inner_select(sql_text):
    """提取 DWS/HDW/ODS 两层聚合查询中的内层 SELECT。"""
    body = extract_generated_layer_sql_body(sql_text)
    span = find_metric_row_inner_select_span(body)
    if not span:
        return ''
    return body[span[0]:span[1]].strip()


def replace_wnbi_date_with_date_cast(expression):
    """HDW 执行库不保证存在 WNBI_DATE，分组时改用原生 date cast。"""
    if not expression:
        return expression
    return re.sub(
        r'\bWNBI_DATE\s*\(\s*([^)]+?)\s*\)',
        r'CAST(\1 AS date)',
        expression,
        flags=re.IGNORECASE,
    )


def rewrite_base_table_refs_to_top_derived_alias_scope(expression, source_select_sql):
    """把内层基表字段引用改写成顶层 FROM 派生表可见字段。"""
    result = expression or ''
    if not result or not source_select_sql:
        return result

    inner_select, derived_alias = extract_top_level_derived_from_select(source_select_sql)
    if not inner_select or not derived_alias:
        return result

    inner_alias_to_table, _inner_table_to_alias = extract_table_alias_map(inner_select)
    expression_map = extract_select_expression_map_from_select(inner_select)
    if not expression_map:
        return result

    ref_to_output = {}
    ambiguous_refs = set()
    for output_field, source_expr in expression_map.items():
        source_field = parse_simple_qualified_field(source_expr)
        if not source_field:
            continue
        qualifier, field = source_field
        source_table = inner_alias_to_table.get(qualifier.upper(), qualifier.upper())
        replacement = f"{derived_alias}.{output_field}"
        refs = {
            f"{qualifier.upper()}.{field.upper()}",
            f"{source_table.upper()}.{field.upper()}",
        }
        for ref in refs:
            previous = ref_to_output.get(ref)
            if previous and previous != replacement:
                ambiguous_refs.add(ref)
            else:
                ref_to_output[ref] = replacement

    for ref in ambiguous_refs:
        ref_to_output.pop(ref, None)
    for ref, replacement in sorted(ref_to_output.items(), key=lambda item: len(item[0]), reverse=True):
        qualifier, field = ref.split('.', 1)
        result = re.sub(
            rf'\b{re.escape(qualifier)}\s*\.\s*{re.escape(field)}\b',
            replacement,
            result,
            flags=re.IGNORECASE,
        )
    output_fields = ordered_unique_upper(expression_map.keys())
    for field in sorted(output_fields, key=len, reverse=True):
        result = re.sub(
            rf'(?<![.@])\b{re.escape(field)}\b(?!\s*\()',
            f'{derived_alias}.{field}',
            result,
            flags=re.IGNORECASE,
        )
    return result


def project_nested_dws_metric_row_hdw_query(
    dws_sql,
    dws_table,
    dws_source_sql,
    dws_calc_alias,
    extract_logic,
):
    """把 DWS_METRIC_ROW 两层聚合查询可证明地投影成 HDW_METRIC_ROW 查询。"""
    inner_select = extract_metric_row_inner_select(dws_sql)
    if not inner_select:
        return '', ''
    scoped_dws_source_sql = strip_runtime_current_date_filter_lines(dws_source_sql)
    source_select = extract_select_from_insert_target(scoped_dws_source_sql, dws_table)
    if not source_select:
        return '', ''
    inlined_source_select = inline_temp_sources_as_derived_tables(scoped_dws_source_sql, source_select)
    if not inlined_source_select:
        inlined_source_select = inline_temp_sources_as_derived_tables(
            scoped_dws_source_sql,
            source_select,
            projection_by_target=build_latest_projection_map_by_target(scoped_dws_source_sql),
        )
    if not inlined_source_select or select_uses_temp_sources(inlined_source_select):
        return '', ''
    temp_source_table = extract_source_table_from_select(source_select)
    temp_source_alias = (
        extract_source_table_alias_from_select(source_select, temp_source_table)
        if temp_source_table
        else ''
    ) or temp_source_table
    target_columns = set(extract_insert_target_columns(scoped_dws_source_sql, dws_table))
    top_alias_to_table, _top_table_to_alias = extract_top_level_table_alias_map(inlined_source_select)
    top_table_alias_counts = defaultdict(int)
    for alias, table in top_alias_to_table.items():
        if alias and table and alias.upper() != table.upper():
            top_table_alias_counts[table.upper()] += 1

    def project_to_inlined_source_scope(expression):
        projected = project_expression_through_extract_sql(
            expression,
            dws_table,
            scoped_dws_source_sql,
            upstream_alias=dws_calc_alias,
            expand_temp_projections=False,
        )
        if temp_source_table and temp_source_alias and temp_source_table.upper() != temp_source_alias.upper():
            projected = re.sub(
                rf'\b{re.escape(temp_source_table)}\.',
                f'{temp_source_alias}.',
                projected or '',
                flags=re.IGNORECASE,
            )
        for alias, table in sorted(top_alias_to_table.items(), key=lambda item: len(item[0]), reverse=True):
            if (
                alias
                and table
                and alias.upper() != table.upper()
                and top_table_alias_counts[table.upper()] == 1
            ):
                projected = re.sub(
                    rf'\b{re.escape(alias)}\.',
                    f'{table}.',
                    projected or '',
                    flags=re.IGNORECASE,
                )
        projected = project_dimension_key_expression_through_extract_sql(
            projected,
            dws_table,
            scoped_dws_source_sql,
        )
        projected = rewrite_base_table_refs_to_top_derived_alias_scope(
            projected,
            inlined_source_select,
        )
        projected = simplify_metric_case_conditions(projected)
        projected = simplify_redundant_expression_parentheses(projected)
        return projected

    inner_metric_expression = extract_metric_expression_from_calculation_sql(
        inner_select,
        value_aliases=('DWS_METRIC_VALUE',),
    )
    if not inner_metric_expression:
        return '', ''

    projected_inner_metric = project_to_inlined_source_scope(inner_metric_expression)
    if (
        not projected_inner_metric
        or expression_has_qualifier(projected_inner_metric, dws_table)
        or expression_has_qualifier(projected_inner_metric, dws_calc_alias)
    ):
        return '', ''

    group_by_items = extract_top_level_group_by_items(inner_select)
    if not group_by_items:
        return '', ''
    simple_group_fields = {
        field_ref[1]
        for field_ref in (parse_simple_field_reference(item) for item in group_by_items)
        if field_ref and field_ref[0] == (dws_table or '').upper()
    }

    def projection_uses_dimension_table(expression):
        for qualifier in extract_expression_qualifiers(expression):
            source_table = top_alias_to_table.get(qualifier.upper(), qualifier.upper())
            if source_table.startswith('DIM_'):
                return True
        return False

    def has_paired_natural_group_field(field_name):
        field_name = (field_name or '').upper()
        if not field_name.endswith('_KEY'):
            return False
        prefix = field_name[:-len('_KEY')]
        return any(
            f"{prefix}_{suffix}" in simple_group_fields
            for suffix in ('NO', 'SOID', 'ID')
        )

    projected_group_by_items = []
    primary_group_qualifiers = {
        item.upper()
        for item in (dws_table, dws_calc_alias)
        if item
    }
    for group_item in group_by_items:
        group_qualifiers = set(extract_expression_qualifiers(group_item))
        if group_qualifiers and group_qualifiers.isdisjoint(primary_group_qualifiers):
            continue
        non_primary_group_qualifiers = group_qualifiers - primary_group_qualifiers
        projected_group_item = project_to_inlined_source_scope(group_item)
        projected_group_item = replace_wnbi_date_with_date_cast(projected_group_item)
        if non_primary_group_qualifiers and (
            not projected_expression_visible_in_top_level_scope(inlined_source_select, projected_group_item)
            or not select_supports_projected_expression(inlined_source_select, projected_group_item)
        ):
            continue
        field_ref = parse_simple_field_reference(group_item)
        if (
            projected_group_item
            and field_ref
            and field_ref[0] == (dws_table or '').upper()
            and projected_expression_uses_only_unfiltered_ignorable_dimension(
                inlined_source_select,
                projected_group_item,
            )
        ):
            continue
        if (
            projected_group_item
            and field_ref
            and field_ref[0] == (dws_table or '').upper()
            and has_paired_natural_group_field(field_ref[1])
            and (projection_uses_dimension_table(projected_group_item) or not extract_expression_qualifiers(projected_group_item))
        ):
            continue
        if (
            projected_group_item
            and field_ref
            and field_ref[0] == (dws_table or '').upper()
            and field_ref[1] not in target_columns
            and expression_has_qualifier(projected_group_item, dws_table)
        ):
            continue
        if (
            not projected_group_item
            or expression_has_qualifier(projected_group_item, dws_table)
            or expression_has_qualifier(projected_group_item, dws_calc_alias)
        ):
            return '', ''
        projected_group_by_items.append(projected_group_item)
    projected_group_by_items = ordered_unique(projected_group_by_items)

    try:
        projected_filter_conditions = project_generated_layer_where_conditions(
            dws_sql,
            dws_table,
            scoped_dws_source_sql,
            upstream_alias=dws_calc_alias,
            extract_logic=extract_logic,
            include_nested_conditions=True,
            expand_temp_projections=False,
            context_label='HDW',
        )
    except UntraceableTimeFieldError:
        projected_filter_conditions = project_generated_layer_where_conditions(
            dws_sql,
            dws_table,
            scoped_dws_source_sql,
            upstream_alias=dws_calc_alias,
            extract_logic=extract_logic,
            include_nested_conditions=True,
            skip_query_time_filters=True,
            expand_temp_projections=False,
            context_label='HDW',
        )
    projected_filter_conditions = [
        project_to_inlined_source_scope(condition)
        for condition in (projected_filter_conditions or [])
    ]
    raise_if_projected_conditions_use_default_query_time(
        inlined_source_select,
        projected_filter_conditions,
        target_layer='HDW',
        source_layer='DWS',
    )
    source_select_expression = ' AND '.join(
        [projected_inner_metric, *projected_group_by_items, *(projected_filter_conditions or [])]
    )
    source_select_for_render = drop_unused_left_joins_for_projected_expression(
        inlined_source_select,
        source_select_expression,
    )
    source_select_for_render = rewrite_projected_dimension_joins_to_hdw_sources(
        source_select_for_render,
        source_select_expression,
        extract_logic,
    )
    source_select_for_render = strip_top_level_where_conditions(
        source_select_for_render,
        contains_runtime_current_date_filter_condition,
    )
    derived_source_alias = first_top_level_source_alias(source_select_for_render)
    source_select_for_render = trim_top_level_derived_source_select_outputs(
        source_select_for_render,
        derived_source_alias,
        extract_required_fields_for_derived_alias(source_select_expression, derived_source_alias),
    )
    if (
        not projected_expression_visible_in_top_level_scope(source_select_for_render, source_select_expression)
        or not select_supports_projected_expression(source_select_for_render, source_select_expression)
    ):
        return '', ''

    if is_direct_count_metric_expression(projected_inner_metric):
        hdw_measure_expression = projected_inner_metric
        direct_source_select = source_select_for_render
        direct_filter_conditions = projected_filter_conditions
        inner_source_select, derived_alias = extract_top_level_derived_from_select(source_select_for_render)
        if inner_source_select and derived_alias:
            _inner_alias_to_table, inner_table_to_alias = extract_table_alias_map(inner_source_select)
            expanded_filter_conditions = [
                normalize_expression_aliases(
                    expand_derived_field_references(condition, source_select_for_render),
                    inner_table_to_alias,
                )
                for condition in (projected_filter_conditions or [])
            ]
            expanded_expression = ' AND '.join([hdw_measure_expression, *expanded_filter_conditions])
            if (
                expanded_filter_conditions
                and not any(expression_has_qualifier(condition, derived_alias) for condition in expanded_filter_conditions)
                and projected_expression_visible_in_top_level_scope(inner_source_select, expanded_expression)
                and select_supports_projected_expression(inner_source_select, expanded_expression)
            ):
                direct_source_select = inner_source_select
                direct_filter_conditions = expanded_filter_conditions
        hdw_query = render_metric_sql_from_source_select(
            direct_source_select,
            hdw_measure_expression,
            'HDW_VALUE',
            strip_grouping=True,
            strip_query_scope_filters=True,
        )
        if not hdw_query:
            return '', ''
        hdw_query = append_projected_filter_conditions(
            hdw_query,
            direct_filter_conditions,
            target_layer='HDW',
            source_layer='DWS',
        )
        hdw_query = repair_missing_derived_select_output_aliases(hdw_query)
        hdw_query = rewrite_hdw_dim_time_snapshot_cross_join(hdw_query)
        validate_generated_sql_syntax_quality(hdw_query, 'HDW')
        return hdw_query, hdw_measure_expression

    hdw_measure_expression = f"SUM({strip_balanced_outer_parentheses(projected_inner_metric)})"
    hdw_measure_expression = simplify_metric_case_conditions(hdw_measure_expression)
    hdw_measure_expression = simplify_redundant_expression_parentheses(hdw_measure_expression)
    hdw_query = render_metric_sql_from_source_select(
        source_select_for_render,
        hdw_measure_expression,
        'HDW_VALUE',
        strip_grouping=True,
        strip_query_scope_filters=True,
        inner_group_by_expressions=projected_group_by_items,
        normalize_inner_group_by_expressions=False,
    )
    if not hdw_query:
        return '', ''
    hdw_query = append_metric_row_inner_projected_filter_conditions(
        hdw_query,
        projected_filter_conditions,
        target_layer='HDW',
        source_layer='DWS',
    )
    # 麻醉人次嵌套聚合：派生表 M 的物理字段是 ANES_EXEC_ID，DWS 侧叫 ANES_RECORD_ID。
    hdw_query = re.sub(r'(?i)\bM\.ANES_RECORD_ID\b', 'M.ANES_EXEC_ID', hdw_query)
    hdw_query = repair_missing_derived_select_output_aliases(hdw_query)
    hdw_query = rewrite_hdw_dim_time_snapshot_cross_join(hdw_query)
    validate_generated_sql_syntax_quality(hdw_query, 'HDW')
    return hdw_query, hdw_measure_expression


def generate_hdw_sql(caliber_info, extract_logic, dws_measure_expression=None, dws_sql=None):
    """生成 HDW 层 SQL：只允许从已生成 DWS SQL 和 DWS source_sql 确定投影。"""
    ads_table = caliber_info.get('fact_table', '')

    ads_select_sql = ''
    dws_table = ''
    direct_dws_tables = (
        find_direct_dws_tables_from_generated_ads_sql(dws_sql, extract_logic)
        if dws_sql and is_direct_dws_reuse_generated_sql(dws_sql)
        else []
    )

    if direct_dws_tables:
        dws_table = direct_dws_tables[0]
    elif ads_table:
        # 从抽取逻辑中查找 ADS 表的映射
        ads_mapping = extract_logic.get(ads_table.upper(), {})
        ads_source_sql = ads_mapping.get('source_sql', '')

        if not ads_source_sql:
            print(f"  ⚠️  未找到 ADS 表 {ads_table} 的 source_sql，无法生成 HDW 层 SQL")
            return None

        # 从 ADS 的 source_sql 中提取 DWS 表名
        ads_select_sql = extract_select_from_insert_target(ads_source_sql, ads_table)
        dws_table = extract_source_table_from_select(ads_select_sql)
        if not dws_table:
            resolved_select_sql, resolved_dws_table = resolve_dws_source_select(ads_select_sql)
            if resolved_select_sql:
                ads_select_sql = resolved_select_sql
                dws_table = resolved_dws_table
                print(f"  ℹ️  ADS 顶层 FROM 为派生表，已下钻到 DWS 来源 SELECT: {dws_table}")

        if not dws_table:
            print(f"  ⚠️  从 ADS 表 {ads_table} 的 source_sql 中未识别出 DWS 表")
            return None
    else:
        dws_table = find_direct_dws_table_from_custom_sql(caliber_info, extract_logic)
        if not dws_table and dws_sql:
            dws_table = extract_source_table_from_select(extract_select_from_source_sql(dws_sql))
        if not dws_table:
            print("  ⚠️  无 ADS 事实表，且无法从 DWS 计算 SQL 确定 DWS 来源表")
            return None

    if dws_sql:
        dws_measure_expression = extract_metric_expression_from_generated_layer_sql(dws_sql, 'DWS_VALUE')
        dws_measure_expression = expand_unqualified_aliases_from_layer_sql(dws_measure_expression, dws_sql)

    dim_equivalent_note = ''
    dws_measure_expression, dim_equivalent_note = rewrite_dim_surrogate_key_metric_expression(
        dws_measure_expression,
        caliber_info,
    )
    if dim_equivalent_note:
        print(f"  ℹ️ 口径等价改写：{dim_equivalent_note}")

    primary_dws_table = dws_table
    primary_dws_mapping = extract_logic.get(primary_dws_table.upper(), {}) if primary_dws_table else {}
    primary_dws_source_sql = primary_dws_mapping.get('source_sql', '')
    primary_dws_calc_alias = (
        extract_primary_table_alias_from_calculation_sql(dws_sql, primary_dws_table)
        if dws_sql and primary_dws_table
        else primary_dws_table
    )

    if ads_select_sql:
        projected_source_table = choose_source_table_for_projected_expression(
            ads_select_sql,
            dws_measure_expression,
            dws_table,
        )
        if not (
            projected_source_table.upper().startswith('DIM_')
            and dws_table.upper().startswith('DWS_')
        ):
            dws_table = projected_source_table
    
    # 查找 DWS 表的映射
    dws_mapping = extract_logic.get(dws_table.upper(), {})
    dws_source_sql = dws_mapping.get('source_sql', '')
    
    if not dws_source_sql:
        print(f"  ⚠️  未找到 DWS 表 {dws_table} 的 source_sql，无法生成 HDW 层 SQL")
        return None
    
    print(f"  📝 从 DWS 表 {dws_table} 的 source_sql 反推 HDW 层 SQL")
    
    if not dws_measure_expression:
        raise ValueError(
            f"HDW 生成失败：缺少已生成 DWS SQL 的 DWS_VALUE 表达式，禁止退回默认计数或猜测生成"
        )

    dws_calc_alias = (
        extract_primary_table_alias_from_calculation_sql(dws_sql, dws_table)
        if dws_sql
        else dws_table
    )
    unprojected_fields = unprojected_unqualified_expression_fields(
        dws_measure_expression,
        dws_table,
        dws_source_sql,
    )
    if unprojected_fields:
        raise ValueError(
            f"HDW 度量表达式字段映射失败：DWS 表达式字段 {', '.join(unprojected_fields)} "
            f"未在 {dws_table} source_sql 输出字段中找到，请补充字段映射，禁止猜测生成。"
            f"表达式：{dws_measure_expression}"
        )
    hdw_measure_expression = project_expression_through_extract_sql(
        dws_measure_expression,
        dws_table,
        dws_source_sql,
        upstream_alias=dws_calc_alias,
    )
    if (
        not hdw_measure_expression
        or expression_has_qualifier(hdw_measure_expression, dws_table)
        or expression_has_qualifier(hdw_measure_expression, dws_calc_alias)
    ):
        raise ValueError(
            f"HDW 度量表达式字段映射失败：DWS 表达式未能完整投影到 HDW 字段，"
            f"请补充 {dws_table} source_sql 字段映射，禁止猜测生成。表达式：{dws_measure_expression}"
        )
    hdw_measure_expression = simplify_metric_case_conditions(hdw_measure_expression)
    hdw_measure_expression = project_dimension_key_expression_through_extract_sql(
        hdw_measure_expression,
        dws_table,
        dws_source_sql,
    )
    hdw_measure_expression = simplify_metric_case_conditions(hdw_measure_expression)
    hdw_measure_expression = simplify_redundant_expression_parentheses(hdw_measure_expression)
    print(f"  ✅ 从 DWS 计算表达式投影 HDW 表达式: {hdw_measure_expression[:100]}...")

    projected_filter_conditions = None
    projected_filter_error = None
    try:
        projected_filter_conditions = project_generated_layer_where_conditions(
            dws_sql,
            dws_table,
            dws_source_sql,
            upstream_alias=dws_calc_alias,
            extract_logic=extract_logic,
            include_nested_conditions=not bool(ads_table),
            context_label='HDW',
        )
    except ValueError as exc:
        projected_filter_error = exc

    projected_filter_conditions_for_append = projected_filter_conditions
    source_select_expression = hdw_measure_expression
    if projected_filter_conditions and (
        extract_qualified_field_refs(hdw_measure_expression)
        or is_single_constant_sum_expression(hdw_measure_expression)
    ):
        source_select_expression = ' AND '.join(
            [hdw_measure_expression, *projected_filter_conditions]
        )

    source_select_sql = find_source_select_for_projected_expression(
        dws_source_sql,
        dws_table,
        source_select_expression,
        allow_temp_source_inlining=True,
    )
    if not source_select_sql and source_select_expression != hdw_measure_expression:
        source_select_sql = find_source_select_for_projected_expression(
            dws_source_sql,
            dws_table,
            hdw_measure_expression,
            allow_temp_source_inlining=True,
        )
    if source_select_sql:
        source_select_sql = drop_unused_dimension_left_joins_for_projected_expression(
            source_select_sql,
            source_select_expression,
        )
        source_select_sql = rewrite_projected_dimension_joins_to_hdw_sources(
            source_select_sql,
            source_select_expression,
            extract_logic,
        )
        hdw_measure_expression = rewrite_base_table_refs_to_top_derived_alias_scope(
            hdw_measure_expression,
            source_select_sql,
        )
        if projected_filter_conditions:
            projected_filter_conditions_for_append = [
                rewrite_base_table_refs_to_top_derived_alias_scope(condition, source_select_sql)
                for condition in projected_filter_conditions
            ]
        hdw_query = render_metric_sql_from_source_select(
            source_select_sql,
            hdw_measure_expression,
            'HDW_VALUE',
            strip_grouping=True,
            strip_query_scope_filters=True,
        )
    else:
        hdw_query = build_hdw_query_with_projected_derived_dws_joins(
            dws_sql,
            dws_table,
            dws_source_sql,
            dws_calc_alias,
            hdw_measure_expression,
            extract_logic,
        )

    if not hdw_query:
        nested_hdw_query, nested_hdw_measure_expression = project_nested_dws_metric_row_hdw_query(
            dws_sql,
            dws_table,
            dws_source_sql,
            dws_calc_alias,
            extract_logic,
        )
        if nested_hdw_query:
            hdw_query = nested_hdw_query
            hdw_measure_expression = nested_hdw_measure_expression
            projected_filter_conditions = []
            projected_filter_conditions_for_append = []
            projected_filter_error = None
            print(f"  ✅ 从 DWS 内层聚合查询投影 HDW 表达式: {hdw_measure_expression[:100]}...")

    if not hdw_query and primary_dws_table:
        fallback_query = build_hdw_query_from_primary_dws_join_source(
            dws_sql,
            primary_dws_table,
            primary_dws_source_sql,
            primary_dws_calc_alias,
            dws_measure_expression,
            extract_logic,
        )
        if fallback_query:
            hdw_query = fallback_query
            projected_filter_conditions = []
            projected_filter_conditions_for_append = []
            projected_filter_error = None
            print("  ✅ 已复用主 DWS 抽取链路和可追溯 JOIN 来源生成 HDW SQL")

    if not hdw_query:
        raise ValueError(
            f"HDW 生成失败：无法从 {dws_table} source_sql 唯一确定 HDW 来源 SELECT/FROM/JOIN，禁止猜测生成"
        )
    hdw_query = resolve_public_caliber_placeholders(
        hdw_query,
        db_config=CURRENT_DB_CONFIG,
        context_label='HDW',
    )
    unresolved = remaining_unresolved_placeholders(
        hdw_query,
        allowed_placeholders={'@kssj', '@jssj', '@hospital_key', '@hospital_soid', '@PC_HOSP_SCOPE_SOID'},
    )
    if unresolved:
        raise ValueError(
            f"HDW 生成失败：source_sql 中仍有未解析占位符 {', '.join(unresolved)}，禁止猜测替换"
        )

    if not hdw_query:
        raise ValueError(
            f"HDW 生成失败：无法从 {dws_table} source_sql 明确复用源端 SELECT/FROM/JOIN，禁止猜测生成"
        )
    try:
        if projected_filter_error:
            raise projected_filter_error
        hdw_query = append_projected_filter_conditions(
            hdw_query,
            projected_filter_conditions_for_append,
            target_layer='HDW',
            source_layer='DWS',
            upstream_source_sql=dws_source_sql,
        )
    except UntraceableTimeFieldError:
        raise
    except ValueError:
        filtered_count_query = ''
        if is_direct_count_metric_expression(hdw_measure_expression) and projected_filter_conditions:
            filtered_source_select_expression = ' AND '.join(
                [hdw_measure_expression, *projected_filter_conditions]
            )
            filtered_source_select_sql = find_source_select_for_projected_expression(
                dws_source_sql,
                dws_table,
                filtered_source_select_expression,
                allow_temp_source_inlining=True,
            )
            if filtered_source_select_sql:
                filtered_source_select_sql = drop_unused_dimension_left_joins_for_projected_expression(
                    filtered_source_select_sql,
                    filtered_source_select_expression,
                )
                filtered_hdw_measure_expression = rewrite_base_table_refs_to_top_derived_alias_scope(
                    hdw_measure_expression,
                    filtered_source_select_sql,
                )
                filtered_projected_filter_conditions = [
                    rewrite_base_table_refs_to_top_derived_alias_scope(condition, filtered_source_select_sql)
                    for condition in projected_filter_conditions
                ]
                filtered_count_query = render_metric_sql_from_source_select(
                    filtered_source_select_sql,
                    filtered_hdw_measure_expression,
                    'HDW_VALUE',
                    strip_grouping=True,
                    strip_query_scope_filters=True,
                )
                if filtered_count_query:
                    try:
                        filtered_count_query = append_projected_filter_conditions(
                            filtered_count_query,
                            filtered_projected_filter_conditions,
                            target_layer='HDW',
                            source_layer='DWS',
                        )
                    except ValueError:
                        filtered_count_query = ''
        if filtered_count_query:
            hdw_query = filtered_count_query
        else:
            fallback_query = ''
            if primary_dws_table:
                fallback_query = build_hdw_query_from_primary_dws_join_source(
                    dws_sql,
                    primary_dws_table,
                    primary_dws_source_sql,
                    primary_dws_calc_alias,
                    dws_measure_expression,
                    extract_logic,
                )
            if fallback_query:
                hdw_query = fallback_query
            else:
                raise
    hdw_query = resolve_public_caliber_placeholders(
        hdw_query,
        db_config=CURRENT_DB_CONFIG,
        context_label='HDW',
    )
    unresolved = remaining_unresolved_placeholders(
        hdw_query,
        allowed_placeholders={'@kssj', '@jssj', '@hospital_key', '@hospital_soid', '@PC_HOSP_SCOPE_SOID'},
    )
    if unresolved:
        raise ValueError(
            f"HDW 生成失败：source_sql 中仍有未解析占位符 {', '.join(unresolved)}，禁止猜测替换"
        )
    if str(ads_table or '').upper() == 'ADS_OPER_ANES_PROC_D':
        # 派生表 M 输出的物理字段是 ANES_EXEC_ID，DWS 侧叫 ANES_RECORD_ID；
        # 这里把派生表内部的引用改成物理字段，保留外层 ANES_RECORD_ID 别名。
        # 必须在 repair_missing_derived_select_output_aliases 之前改写，
        # 否则校验仍按旧字段名要求 M 输出 ANES_RECORD_ID。
        hdw_query = re.sub(
            r'(?i)\bM\.ANES_RECORD_ID\b',
            'M.ANES_EXEC_ID',
            hdw_query,
        )
    hdw_query = repair_missing_derived_select_output_aliases(hdw_query)
    hdw_query = rewrite_hdw_dim_time_snapshot_cross_join(hdw_query)

    equivalence_comment = f"-- 口径等价改写：{dim_equivalent_note}\n" if dim_equivalent_note else ""
    sql = f"""-- ===== HDW 层计算 SQL =====
-- 指标：{caliber_info.get('caliber_code')} ({caliber_info.get('indicator_name')})
-- 数据来源：从 DWS 表 {dws_table} 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式
{equivalence_comment}
{hdw_query}
"""

    validate_generated_sql_syntax_quality(sql, 'HDW')
    return sql, hdw_measure_expression


def extract_field_definition_from_source_sql(source_sql, field_name):
    """从 source_sql 中提取字段的定义（CASE WHEN 表达式）
    
    返回：字段定义表达式（不包含 AS field_name）
    """
    import re
    
    # 尝试匹配 CASE WHEN ... AS field_name 或 CASE WHEN ... field_name 格式
    pattern = r'(CASE\s+WHEN[^;]*?END)\s+(?:AS\s+)?' + re.escape(field_name) + r'\b'
    match = re.search(pattern, source_sql, re.IGNORECASE | re.DOTALL)
    if match:
        return match.group(1).strip()
    
    # 尝试匹配 MAX(CASE WHEN ... END) AS field_name 格式
    pattern = r'(MAX\s*\(\s*CASE\s+WHEN[^;]*?END\s*\))\s+(?:AS\s+)?' + re.escape(field_name) + r'\b'
    match = re.search(pattern, source_sql, re.IGNORECASE | re.DOTALL)
    if match:
        return match.group(1).strip()
    
    return None


def convert_field_def_to_hdw_condition(field_def, field_name, dws_source_sql):
    """将字段定义转换为 HDW 层的条件描述
    
    返回：条件描述字符串
    """
    import re
    
    # 如果是 MAX(...) 格式，提取内部表达式
    max_match = re.match(r'MAX\s*\(\s*(CASE\s+WHEN.*)\s*\)\s*$', field_def, re.IGNORECASE | re.DOTALL)
    if max_match:
        field_def = max_match.group(1).strip()
    
    # 提取 CASE WHEN condition THEN 1 ELSE 0 END 中的 condition
    pattern = r'CASE\s+WHEN\s+(.+?)\s+THEN\s+1\s+ELSE\s+0\s+END'
    match = re.search(pattern, field_def, re.IGNORECASE | re.DOTALL)
    if match:
        condition = match.group(1).strip()
        # 简化条件显示
        if len(condition) > 200:
            condition = condition[:200] + "..."
        return condition
    
    return None


def extract_ods_tables_from_source_sql(source_sql, extract_logic=None, hdw_table=None):
    """从source_sql中提取所有ODS层的表名
    新版逻辑：优先根据HDW表的field_mapping提取源表名，其次根据line_flag_name字段判断
    如果未提供抽取逻辑则回退到表前缀判断（DWD_前缀）
    返回格式：表名列表（如 ['ORDER_INP_DRUG_ITEM_D', 'ORDER_INP_ITEM_D']）
    """
    if not source_sql:
        return []
    
    import re
    
    # 提取SELECT部分
    select_sql = extract_select_from_source_sql(source_sql)
    if not select_sql:
        return []
    
    # 查找FROM子句和JOIN子句中的所有表名（不限制前缀）
    # 匹配模式：FROM table_name 或 JOIN table_name
    # 支持带模式名的表名（如 ODR60.TABLE 或 @HDW_SCHEMA.TABLE）
    
    all_tables = []
    
    # 匹配 FROM 后的表名 - 匹配任意表名
    from_pattern = r'\bFROM\s+(?:@?\w+\.)?([A-Z][A-Z0-9_]*)\b'
    from_matches = re.findall(from_pattern, select_sql, re.IGNORECASE)
    all_tables.extend(from_matches)
    
    # 匹配 JOIN 后的表名
    join_pattern = r'\bJOIN\s+(?:@?\w+\.)?([A-Z][A-Z0-9_]*)\b'
    join_matches = re.findall(join_pattern, select_sql, re.IGNORECASE)
    all_tables.extend(join_matches)
    
    # 去重并保持顺序
    seen = set()
    unique_tables = []
    for table in all_tables:
        table_upper = table.upper()
        if table_upper not in seen:
            seen.add(table_upper)
            unique_tables.append(table_upper)

    explicit_ods_tables = []
    for schema, table in re.findall(
        r'\b(?:FROM|JOIN)\s+`?(ODS(?:_[A-Z0-9_]+)?)`?\s*\.\s*`?([A-Z][A-Z0-9_]*)`?\b',
        select_sql,
        re.IGNORECASE,
    ):
        ref = normalize_ods_table_ref(schema, table)
        if ref:
            explicit_ods_tables.append(ref)
    explicit_ods_tables = ordered_unique_upper(explicit_ods_tables)
    if explicit_ods_tables:
        return explicit_ods_tables
    
    # 如果没有提供抽取逻辑，使用旧的前缀判断逻辑
    if extract_logic is None:
        ods_tables = []
        for table in unique_tables:
            if table.startswith(('DWD_')):
                ods_tables.append(table)
        return ods_tables
    
    # 策略1：如果提供了HDW表名，优先从field_mapping中提取源表名
    if hdw_table:
        hdw_mapping = extract_logic.get(hdw_table.upper())
        if hdw_mapping:
            field_mapping = hdw_mapping.get('field_mapping', {})
            # 从field_mapping的值中提取源表名
            source_tables = set()
            for value in field_mapping.values():
                # 值格式如 "DWD_TABLE.FIELD_NAME FIELD_NAME" 或 "表名.字段名 别名"
                parts = value.strip().split('.')
                if len(parts) >= 2:
                    # 提取表名，去除可能的模式前缀
                    table_name = parts[0].strip()
                    # 如果有模式前缀如 ODR60.TABLE，取最后一部分
                    if '.' in table_name:
                        table_name = table_name.split('.')[-1]
                    source_tables.add(table_name.upper())
            
            # 检查这些源表名是否在unique_tables中
            ods_tables_from_mapping = []
            for table in unique_tables:
                if table in source_tables:
                    ods_tables_from_mapping.append(table)
            
            if ods_tables_from_mapping:
                return ods_tables_from_mapping
    
    # 策略2：根据抽取逻辑中的line_flag_name过滤ODS层表
    ods_tables = []
    for table in unique_tables:
        mapping = extract_logic.get(table)
        if mapping:
            line_flag_name = mapping.get('line_flag_name', '').lower()
            if line_flag_name in ['dwd', 'ods']:
                ods_tables.append(table)
        else:
            # 如果表不在抽取逻辑中，根据表前缀判断（兼容性处理）
            if table.startswith(('DWD_')):
                ods_tables.append(table)
    
    return ods_tables


def extract_hdw_main_table_from_generated_sql(hdw_sql):
    """从已生成 HDW 计算 SQL 中识别真实 HDW 主来源表，支持外层派生表包装。"""
    select_sql = extract_select_from_source_sql(hdw_sql)
    direct_table = extract_source_table_from_select(select_sql)
    if direct_table and not is_temp_table_ref('', direct_table):
        return direct_table
    for table in extract_source_tables_from_sql(select_sql or hdw_sql):
        table_upper = str(table or '').upper()
        if not table_upper or is_temp_table_ref('', table_upper):
            continue
        if table_upper.startswith(('ADS_', 'DWS_', 'DIM_')):
            continue
        if table_upper.endswith('_METRIC_ROW'):
            continue
        return table_upper
    return ''


def generate_ods_sql(caliber_info, extract_logic, hdw_measure_expression=None, hdw_sql=None, refresh_context=None):
    """生成 ODS 层 SQL - 根据 HDW 层计算 SQL 和 HDW 抽取逻辑反推
    
    参数:
    - caliber_info: 指标信息
    - extract_logic: 抽取逻辑
    - hdw_measure_expression: HDW 层的度量表达式（如 CASE WHEN ... END）
    """
    ads_table = caliber_info.get('fact_table', '')

    hdw_main_table = ''
    hdw_sql_source_table = ''
    if hdw_sql:
        hdw_sql_source_table = extract_hdw_main_table_from_generated_sql(hdw_sql)
        if hdw_sql_source_table and not is_temp_table_ref('', hdw_sql_source_table):
            hdw_main_table = hdw_sql_source_table

    if not hdw_main_table:
        if not ads_table:
            print("  ⚠️  无 ADS 事实表，且无法从 HDW 计算 SQL 确定 HDW 来源表")
            return None

        # 从抽取逻辑中查找 ADS 表的映射
        ads_mapping = extract_logic.get(ads_table.upper(), {})
        ads_source_sql = ads_mapping.get('source_sql', '')

        if not ads_source_sql:
            print(f"  ⚠️  未找到 ADS 表 {ads_table} 的 source_sql，无法生成 ODS 层 SQL")
            return None

        # 从 ADS 的 source_sql 中提取 DWS 表名
        ads_select_sql = extract_select_from_source_sql(ads_source_sql)
        dws_table = extract_source_table_from_select(ads_select_sql)

        if not dws_table:
            print(f"  ⚠️  从 ADS 表 {ads_table} 的 source_sql 中未识别出 DWS 表")
            return None

        # 查找 DWS 表的映射
        dws_mapping = extract_logic.get(dws_table.upper(), {})
        dws_source_sql = dws_mapping.get('source_sql', '')

        if not dws_source_sql:
            print(f"  ⚠️  未找到 DWS 表 {dws_table} 的 source_sql，无法生成 ODS 层 SQL")
            return None

        # 从 DWS 的 source_sql 中提取 HDW 表名
        hdw_tables = extract_hdw_tables_from_source_sql(dws_source_sql, extract_logic, dws_table)

        if not hdw_tables:
            print(f"  ⚠️  从 DWS 表 {dws_table} 的 source_sql 中未识别出 HDW 表")
            return None

        # 取第一个HDW表作为主表，查找其source_sql
        hdw_main_table = hdw_tables[0]

    if is_intermediate_library_hdw_table(hdw_main_table):
        print(f"  ℹ️  {hdw_main_table} 在环境中间库表清单中，ODS 层按设计跳过")
        raise LayerGenerationSkip('ODS', INTERMEDIATE_LIBRARY_ODS_SKIP_STATUS)

    ods_source_note = f"从 HDW 表 {hdw_main_table} 的 source_sql 反推"
    datafactory_source_map = None

    force_refresh_datafactory = should_refresh_source_sql()
    ensure_main_kwargs = {
        'force_refresh': force_refresh_datafactory,
    }
    ensure_join_kwargs = {
        'hdw_main_table': hdw_main_table,
        'force_refresh': force_refresh_datafactory,
    }
    if refresh_context is not None:
        ensure_main_kwargs['refresh_context'] = refresh_context
        ensure_join_kwargs['refresh_context'] = refresh_context
    global PREFER_CACHED_DATAFACTORY_EXISTING_SOURCE_SQL
    old_prefer_cached_datafactory_existing = PREFER_CACHED_DATAFACTORY_EXISTING_SOURCE_SQL
    PREFER_CACHED_DATAFACTORY_EXISTING_SOURCE_SQL = False
    try:
        ensure_datafactory_hdw_table_logic(extract_logic, hdw_main_table, **ensure_main_kwargs)
    finally:
        PREFER_CACHED_DATAFACTORY_EXISTING_SOURCE_SQL = old_prefer_cached_datafactory_existing
    ensure_datafactory_hdw_join_table_logic_from_sql(extract_logic, hdw_sql, **ensure_join_kwargs)
    hdw_mapping = extract_logic.get(hdw_main_table.upper(), {})
    hdw_source_sql = hdw_mapping.get('source_sql', '')
    using_datafactory_source = hdw_mapping.get('source_sql_source') == 'datafactory_old_job'

    if using_datafactory_source:
        datafactory_source_map = load_datafactory_old_job_source_sql_map()
        ods_source_note = f"从旧 DataFactory 子作业 {hdw_main_table} 的 SQL 脚本反推"
        if source_sql_reads_wn_intermediate_table(hdw_source_sql):
            print(
                f"  ℹ️  旧 DataFactory HDW 表 {hdw_main_table} 直接读取 WN_ 中间库来源，"
                "ODS 层 SQL 不生成"
            )
            raise LayerGenerationSkip('ODS', INTERMEDIATE_LIBRARY_ODS_SKIP_STATUS)
    elif not hdw_source_sql:
        intermediate_relation = infer_wn_intermediate_relation_for_hdw_table(hdw_main_table)
        if intermediate_relation:
            child_job_name = str(intermediate_relation.get('child_job_name') or '').strip()
            print(
                f"  ℹ️  HDW 表 {hdw_main_table} 命中三方中间库子作业 {child_job_name or 'WN_' + hdw_main_table}，"
                "ODS 层 SQL 无需生成"
            )
            raise LayerGenerationSkip('ODS', INTERMEDIATE_LIBRARY_ODS_SKIP_STATUS)
        raise ValueError(
            f"ODS 生成失败：HDW 表 {hdw_main_table} 缺少 source_sql，"
            "且 DataFactory SQL 中未找到对应子作业"
            f"{datafactory_old_refresh_failure_message()}，无法生成 ODS SQL"
        )
    
    print(f"  📝 {ods_source_note}生成 ODS 层 SQL")

    ods_measure_expression = None
    
    if hdw_sql:
        hdw_measure_expression = extract_metric_expression_from_generated_layer_sql(hdw_sql, 'HDW_VALUE')

    hdw_calc_alias = hdw_main_table
    hdw_primary_alias = hdw_main_table
    source_select_sql = ''
    direct_ods_query = ''
    cte_measure_expression = ''
    direct_ods_query_includes_layer_filters = False
    if hdw_measure_expression:
        nested_hdw_metric_expression = ''
        nested_hdw_inner_select = extract_metric_row_inner_select(hdw_sql) if hdw_sql else ''
        if nested_hdw_inner_select:
            nested_hdw_metric_expression = extract_metric_expression_from_calculation_sql(
                nested_hdw_inner_select,
                'HDW_METRIC_VALUE',
            )
        hdw_source_scope_measure_expression = (
            expand_derived_field_references(hdw_measure_expression, hdw_sql)
            if hdw_sql
            else hdw_measure_expression
        )
        if nested_hdw_metric_expression and expression_has_qualifier(hdw_measure_expression, 'HDW_METRIC_ROW'):
            nested_hdw_source_scope_expression = expand_derived_field_references(
                nested_hdw_metric_expression,
                nested_hdw_inner_select,
            )
            if nested_hdw_source_scope_expression:
                hdw_source_scope_measure_expression = nested_hdw_source_scope_expression
        hdw_primary_alias = (
            extract_primary_table_alias_from_calculation_sql(hdw_sql, hdw_main_table)
            if hdw_sql
            else hdw_main_table
        )
        hdw_calc_alias = hdw_primary_alias
        metric_qualifiers = extract_expression_qualifiers(hdw_measure_expression)
        if len(metric_qualifiers) == 1 and is_temp_table_ref('', metric_qualifiers[0]):
            hdw_calc_alias = metric_qualifiers[0]
        source_scope_qualifiers = extract_expression_qualifiers(hdw_source_scope_measure_expression)
        if len(source_scope_qualifiers) == 1:
            hdw_calc_alias = source_scope_qualifiers[0]
        ods_measure_expression = project_expression_through_extract_sql(
            hdw_source_scope_measure_expression,
            hdw_main_table,
            hdw_source_sql,
            upstream_alias=hdw_calc_alias,
        )
        ods_measure_expression = simplify_metric_case_conditions(ods_measure_expression)
        ods_measure_expression = simplify_redundant_expression_parentheses(ods_measure_expression)
        if ods_measure_expression and ods_measure_expression != hdw_measure_expression:
            print(f"  ✅ 从 HDW 计算表达式投影 ODS 表达式: {ods_measure_expression[:100]}...")

    if not ods_measure_expression:
        raise ValueError(
            f"ODS 生成失败：无法从已生成 HDW SQL 和 {hdw_main_table} source_sql 明确投影 ODS 度量表达式，"
            "无法退回默认计数生成"
        )

    def try_build_datafactory_multi_source_ods_query():
        nonlocal direct_ods_query
        nonlocal direct_ods_query_includes_layer_filters
        if not (using_datafactory_source and hdw_sql and hdw_measure_expression and not direct_ods_query):
            return False
        direct_ods_query = build_multi_source_ods_query_from_hdw_projection(
            hdw_sql,
            hdw_measure_expression,
            hdw_main_table,
            hdw_primary_alias,
            hdw_source_sql,
            extract_logic,
            datafactory_source_map=datafactory_source_map,
            force_refresh_datafactory_dependencies=force_refresh_datafactory,
            refresh_context=refresh_context,
        )
        if direct_ods_query:
            direct_ods_query_includes_layer_filters = True
            print("  ✅ 旧 DataFactory 多表临时链路已按 HDW 字段血缘组合为 ODS CTE 查询")
            return True
        return False

    if expression_has_qualifier(ods_measure_expression, hdw_main_table) or expression_has_qualifier(ods_measure_expression, hdw_calc_alias):
        if using_datafactory_source:
            unresolved_fields = [
                ref
                for ref in extract_qualified_field_refs(ods_measure_expression)
                if (
                    expression_has_qualifier(ref, hdw_main_table)
                    or expression_has_qualifier(ref, hdw_calc_alias)
                )
            ]
            if all_untraceable_hdw_fields_from_wn_intermediate_tables(
                unresolved_fields,
                extract_logic=extract_logic,
                datafactory_source_map=datafactory_source_map,
            ):
                print(
                    f"  ℹ️  旧 DataFactory HDW 表 {hdw_main_table} 的指标字段来自 WN_ 中间库来源，"
                    f"ODS 层 SQL 不生成：{', '.join(unresolved_fields) if unresolved_fields else '未识别具体字段'}"
                )
                raise LayerGenerationSkip('ODS', INTERMEDIATE_LIBRARY_ODS_SKIP_STATUS)
            if try_build_datafactory_multi_source_ods_query():
                ods_measure_expression = hdw_measure_expression
            else:
                skip_status = format_untraceable_hdw_source_ods_skip_status(unresolved_fields)
                print(
                    f"  ℹ️  旧 DataFactory HDW 表 {hdw_main_table} 的 source_sql 未投影 HDW 指标表达式所需字段，"
                    f"ODS 层 SQL 不生成：{', '.join(unresolved_fields) if unresolved_fields else '未识别具体字段'}"
                )
                raise LayerGenerationSkip('ODS', skip_status)
        else:
            raise ValueError(
                f"ODS 生成失败：HDW 表达式未能完整投影到 ODS 来源字段。"
                f"表达式：{hdw_measure_expression}"
            )

    if hdw_sql and hdw_measure_expression and not direct_ods_query:
        hdw_layer_select_sql = extract_select_from_source_sql(strip_sql_line_comments(hdw_sql))
        direct_ods_query = build_hdw_query_with_projected_derived_from_and_joins(
            hdw_layer_select_sql,
            hdw_measure_expression,
            extract_logic,
            value_alias='ODS_VALUE',
        )
        if direct_ods_query:
            direct_ods_query_includes_layer_filters = True
            ods_measure_expression = hdw_measure_expression
            print("  ✅ HDW 派生 FROM/JOIN 已分别投影为 ODS 来源查询")

    if using_datafactory_source and hdw_measure_expression:
        cte_measure_expression = project_expression_through_extract_sql(
            hdw_measure_expression,
            hdw_main_table,
            hdw_source_sql,
            upstream_alias=hdw_calc_alias,
            expand_temp_projections=False,
        )
        cte_measure_expression = simplify_metric_case_conditions(cte_measure_expression)
        cte_measure_expression = simplify_redundant_expression_parentheses(cte_measure_expression)

    try_build_datafactory_multi_source_ods_query()

    required_fields_for_temp_cte = []
    if using_datafactory_source and hdw_sql and hdw_measure_expression:
        hdw_select_for_required = extract_select_from_source_sql(strip_sql_line_comments(hdw_sql))
        if hdw_select_for_required:
            required_fields_for_temp_cte = extract_hdw_required_fields_by_alias(
                hdw_select_for_required,
                hdw_measure_expression,
                [hdw_calc_alias],
            ).get((hdw_calc_alias or '').upper(), [])

    def choose_temp_cte_source_select(candidate_expressions):
        for candidate_expression in candidate_expressions:
            if not candidate_expression:
                continue
            # 旧 DF 链路里度量表达式可能引用 ODS 物理表（如
            # CYCLE_EMERGENCY_RESCUE_STATUS.CYCLE_EMERGENCY_RESCUE_STATUS_ID），
            # 也可能引用 HDW 表名（如 ET_QCTAG_TRAUMA.TRAUMA_ADM_TO_SURG_MIN），
            # 而最终 CTE 只暴露汇总列（ET_RESUS_ID / TRAUMA_ADM_TO_SURG_MIN）。
            # 两种都要先沿 CTE 层逐级追溯成最终可见列，才谈得上选源 SELECT。
            candidate_select = find_temp_cte_source_select_for_projected_expression(
                hdw_source_sql,
                hdw_main_table,
                candidate_expression,
                required_fields=required_fields_for_temp_cte,
            )
            if not candidate_select:
                # 原表达式选不出时，先投影成 CTE 可见列再选
                projected_only = project_metric_expression_through_cte_layers(
                    build_temp_cte_source_select(hdw_source_sql, hdw_main_table),
                    candidate_expression,
                )
                if projected_only == candidate_expression:
                    continue
                candidate_select = find_temp_cte_source_select_for_projected_expression(
                    hdw_source_sql,
                    hdw_main_table,
                    projected_only,
                    required_fields=required_fields_for_temp_cte,
                )
                if not candidate_select:
                    continue
                candidate_expression = projected_only
            if candidate_select:
                projected_expression = project_metric_expression_through_cte_layers(
                    candidate_select,
                    candidate_expression,
                )
                return candidate_select, projected_expression
        return '', ''

    if using_datafactory_source and not direct_ods_query and required_fields_for_temp_cte:
        direct_ods_query = build_exact_target_rows_ods_query(
            hdw_sql,
            hdw_measure_expression,
            hdw_main_table,
            hdw_calc_alias,
            hdw_source_sql,
            required_fields_for_temp_cte,
            datafactory_source_map=datafactory_source_map,
            force_refresh_datafactory_dependencies=force_refresh_datafactory,
            refresh_context=refresh_context,
        )
        if direct_ods_query:
            direct_ods_query_includes_layer_filters = True
            ods_measure_expression = hdw_measure_expression
            print("  ✅ 旧 DataFactory 唯一最终投影已物化为 TARGET_ROWS，并在外层应用 HDW 口径")

    if using_datafactory_source and not direct_ods_query:
        source_select_sql = find_direct_source_select_for_projected_expression(
            hdw_source_sql,
            hdw_main_table,
            ods_measure_expression,
        )
        if source_select_sql:
            print("  ✅ 旧 DataFactory 临时来源已内联为直接 ODS 查询")

    if (
        using_datafactory_source
        and not direct_ods_query
        and not source_select_sql
        and not extract_expression_qualifiers(ods_measure_expression)
    ):
        if (
            cte_measure_expression
            and not expression_has_qualifier(cte_measure_expression, hdw_main_table)
            and not expression_has_qualifier(cte_measure_expression, hdw_calc_alias)
        ):
            direct_ods_query = build_direct_aggregate_ods_query_from_temp_chain(
                hdw_source_sql,
                cte_measure_expression,
                'ODS_VALUE',
            )
            if direct_ods_query:
                ods_measure_expression = cte_measure_expression
                print("  ✅ 旧 DataFactory 临时聚合链路已展开为直接 ODS 查询")

    if not direct_ods_query and not source_select_sql and using_datafactory_source:
        cte_source_select_sql, cte_metric_expression = choose_temp_cte_source_select(
            [cte_measure_expression, ods_measure_expression]
        )
        if cte_source_select_sql:
            source_select_sql = cte_source_select_sql
            ods_measure_expression = cte_metric_expression
            print("  ✅ 旧 DataFactory 临时表链路已保留为 CTE ODS 查询")
    if not direct_ods_query and not source_select_sql and not using_datafactory_source:
        final_cte_source_select_sql = build_final_projection_cte_source_select(
            hdw_source_sql,
            hdw_main_table,
        )
        if final_cte_source_select_sql:
            final_cte_measure_expression = project_metric_expression_to_final_cte_fields(
                final_cte_source_select_sql,
                ods_measure_expression,
            )
            if (
                final_cte_measure_expression != ods_measure_expression
                and projected_expression_uses_renamed_output_field(
                    hdw_source_sql,
                    hdw_main_table,
                    ods_measure_expression,
                )
            ):
                source_select_sql = final_cte_source_select_sql
                ods_measure_expression = final_cte_measure_expression
                print("  ✅ 普通 HDW source_sql 已保留最终字段 CTE 生成 ODS 查询")
    if not direct_ods_query and not source_select_sql:
        source_select_sql = find_source_select_for_projected_expression(
            hdw_source_sql,
            hdw_main_table,
            ods_measure_expression,
            allow_relaxed_ambiguous_candidate=True,
        )
    if (
        using_datafactory_source
        and not direct_ods_query
        and source_select_sql
        and not extract_schema_aware_ods_table_refs(source_select_sql)
    ):
        cte_source_select_sql, cte_metric_expression = choose_temp_cte_source_select(
            [cte_measure_expression, ods_measure_expression]
        )
        if cte_source_select_sql and extract_schema_aware_ods_table_refs(cte_source_select_sql):
            source_select_sql = cte_source_select_sql
            ods_measure_expression = cte_metric_expression
            print("  ✅ 旧 DataFactory 非 ODS 临时候选已切换为 CTE ODS 查询")
    if not direct_ods_query and not source_select_sql:
        # 多段 CREATE TABLE AS + 最终 SELECT TMP 的脚本：
        # 把临时表链路整体内联成 CTE，再在最终 SELECT 上投影 ODS 度量。
        cte_source_select_sql = build_temp_cte_source_select(hdw_source_sql, hdw_main_table)
        if cte_source_select_sql and extract_schema_aware_ods_table_refs(cte_source_select_sql):
            cte_metric_expression = project_metric_expression_through_cte_layers(
                cte_source_select_sql,
                ods_measure_expression,
            )
            if cte_metric_expression:
                source_select_sql = cte_source_select_sql
                ods_measure_expression = cte_metric_expression
                print("  ✅ 旧 DataFactory 多段临时表已内联为 CTE ODS 来源")
    if not direct_ods_query and not source_select_sql:
        raise ValueError(
            f"ODS 生成失败：无法从 {hdw_main_table} source_sql 选择 ODS 来源 SELECT/FROM/JOIN"
        )

    if using_datafactory_source and source_select_sql and not extract_schema_aware_ods_table_refs(source_select_sql):
        raise ValueError(
            f"ODS 生成失败：旧 DataFactory SQL 未解析到可执行来源表，"
            f"候选来源缺少可执行 FROM/JOIN 来源表，无法生成 ODS SQL"
        )

    ods_query = direct_ods_query or render_metric_sql_from_source_select(
        source_select_sql,
        ods_measure_expression,
        'ODS_VALUE',
        strip_grouping=True,
        strip_query_scope_filters=True,
    )
    ods_query = repair_invisible_alias_fallbacks(ods_query)
    ods_query = resolve_public_caliber_placeholders(
        ods_query,
        db_config=CURRENT_DB_CONFIG,
        context_label='ODS',
    )
    unresolved = remaining_unresolved_placeholders(
        ods_query,
        allowed_placeholders={'@kssj', '@jssj', '@hospital_key', '@hospital_soid', '@PC_HOSP_SCOPE_SOID'},
    )
    if unresolved:
        raise ValueError(
            f"ODS 生成失败：source_sql 中仍有未解析占位符 {', '.join(unresolved)}，无法自动替换"
        )
    if not ods_query:
        raise ValueError(
            f"ODS 生成失败：无法从 {hdw_main_table} source_sql 复用源端 SELECT/FROM/JOIN"
        )
    if not direct_ods_query_includes_layer_filters:
        source_select_is_cte = bool(source_select_sql and source_select_sql.strip().upper().startswith('WITH '))
        projected_filter_conditions = None
        if source_select_is_cte:
            try:
                projected_filter_conditions = project_generated_layer_where_conditions(
                    hdw_sql,
                    hdw_main_table,
                    source_select_sql,
                    upstream_alias=hdw_calc_alias,
                    extract_logic=extract_logic,
                    expand_temp_projections=source_select_is_cte,
                    include_nested_conditions=using_datafactory_source,
                    context_label='ODS',
                )
            except ValueError as exc:
                if not (using_datafactory_source and '过滤条件字段映射失败' in str(exc)):
                    raise
                projected_filter_conditions = None
                print("  ✅ ODS CTE 过滤条件投影失败，已回退到原 HDW source_sql 最终字段投影")
        if projected_filter_conditions is None:
            projected_filter_conditions = project_generated_layer_where_conditions(
                hdw_sql,
                hdw_main_table,
                hdw_source_sql,
                upstream_alias=hdw_calc_alias,
                extract_logic=extract_logic,
                expand_temp_projections=not source_select_is_cte,
                include_nested_conditions=using_datafactory_source,
                context_label='ODS',
            )
        try:
            ods_query = append_projected_filter_conditions(
                ods_query,
                projected_filter_conditions,
                target_layer='ODS',
                source_layer='HDW',
            )
        except ValueError as exc:
            can_try_cte_filter_fallback = (
                using_datafactory_source
                and not direct_ods_query
                and source_select_sql
                and not source_select_is_cte
                and '不可见的表别名' in str(exc)
            )
            if not can_try_cte_filter_fallback:
                if '不可见的表别名' not in str(exc):
                    raise
                ods_query = append_projected_filter_conditions(
                    ods_query,
                    projected_filter_conditions,
                    skip_invisible_conditions=True,
                    target_layer='ODS',
                    source_layer='HDW',
                )
                print("  ✅ ODS 过滤条件投影后存在不可见别名，已跳过该附加过滤条件")
                can_try_cte_filter_fallback = False
            if not can_try_cte_filter_fallback:
                pass
            else:
                cte_source_select_sql, cte_metric_expression = choose_temp_cte_source_select(
                    [cte_measure_expression, ods_measure_expression]
                )
                if not cte_source_select_sql:
                    ods_query = append_projected_filter_conditions(
                        ods_query,
                        projected_filter_conditions,
                        skip_invisible_conditions=True,
                        target_layer='ODS',
                        source_layer='HDW',
                    )
                    print("  ✅ ODS 无可用 CTE 兜底，已跳过不可见附加过滤条件")
                    cte_source_select_sql = ''
                if cte_source_select_sql:
                    fallback_query = render_metric_sql_from_source_select(
                        cte_source_select_sql,
                        cte_metric_expression,
                        'ODS_VALUE',
                        strip_grouping=True,
                        strip_query_scope_filters=True,
                    )
                    if not fallback_query:
                        raise
                    fallback_filters = project_generated_layer_where_conditions(
                        hdw_sql,
                        hdw_main_table,
                        hdw_source_sql,
                        upstream_alias=hdw_calc_alias,
                        extract_logic=extract_logic,
                        expand_temp_projections=False,
                        include_nested_conditions=using_datafactory_source,
                        context_label='ODS',
                    )
                    ods_query = append_projected_filter_conditions(
                        fallback_query,
                        fallback_filters,
                        skip_invisible_conditions=True,
                        target_layer='ODS',
                        source_layer='HDW',
                    )
                    print("  ✅ 旧 DataFactory 直接内联过滤不可见，已切换为最终 CTE 字段承接过滤")
    ods_query = strip_increment_placeholder_conditions(ods_query)
    ods_query = quote_string_is_del_literals(ods_query)
    # DataFactory 增量边界占位符（${lowerbound}/${upperbound}/${timestamp}）
    # 不替换也不交付 —— 连同所在条件一起删除。
    ods_query = strip_increment_boundary_template_conditions(ods_query)
    ods_query = strip_empty_where_boolean_groups(ods_query)
    # 旧 DF 增量并集主表在增量条件被剥离后，后段恒为首段子集；按可验证事实折叠。
    ods_query = collapse_unrestricted_union_main_ctes(ods_query)
    ods_query = resolve_public_caliber_placeholders(
        ods_query,
        db_config=CURRENT_DB_CONFIG,
        context_label='ODS',
    )
    unresolved = remaining_unresolved_placeholders(
        ods_query,
        allowed_placeholders={'@kssj', '@jssj', '@hospital_key', '@hospital_soid', '@PC_HOSP_SCOPE_SOID'},
    )
    if unresolved:
        raise ValueError(
            f"ODS 生成失败：source_sql 中仍有未解析占位符 {', '.join(unresolved)}，无法自动替换"
        )
    non_executable_refs = explicit_non_executable_test_ods_refs(ods_query)
    if non_executable_refs:
        raise LayerGenerationSkip(
            'ODS',
            f"{ODS_UNAVAILABLE_SOURCE_SKIP_STATUS}：" + "、".join(non_executable_refs),
        )
    skip_untraceable_residual_public_qctag_ods(
        ods_query,
        datafactory_source_map=datafactory_source_map if using_datafactory_source else None,
    )

    sql = f"""-- ===== ODS 层计算 SQL =====
-- 指标：{caliber_info.get('caliber_code')} ({caliber_info.get('indicator_name')})
-- 数据来源：{ods_source_note}
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

{ods_query}
"""
    sql = promote_dangling_boolean_to_where(sql)
    sql = repair_dangling_comparison_conditions(sql)
    sql = repair_invisible_alias_fallbacks(sql)
    validate_generated_sql_syntax_quality(sql, 'ODS')
    return sql


def generate_all_indicators_sql_to_excel(db_config, extract_logic, excel_output_path):
    """批量生成所有非补录原子指标的四层SQL并保存到Excel文件
    
    参数:
    - db_config: 数据库配置
    - extract_logic: 抽取逻辑
    - excel_output_path: Excel输出文件路径
    """
    import json
    import os
    import pandas as pd
    
    print("📊 开始批量生成所有非补录原子指标的四层SQL...")
    
    # 1. 加载指标清单
    indicators_list_path = INDICATORS_LIST_JSON
    if not os.path.exists(indicators_list_path):
        print(f"  ⚠️  指标清单文件不存在：{indicators_list_path}")
        print("  🔄 正在从数据库导出指标清单...")
        export_indicators_from_db(db_config, indicators_list_path)
    
    try:
        with open(indicators_list_path, 'r', encoding='utf-8') as f:
            indicators = json.load(f)
    except Exception as e:
        print(f"  ❌ 读取指标清单失败：{e}")
        return
    
    print(f"  ✅ 加载到 {len(indicators)} 个指标")
    
    # 2. 筛选非补录指标
    non_supplement_indicators = []
    for indicator in indicators:
        if indicator.get('是否补录') == '非补录':
            non_supplement_indicators.append(indicator)
    
    print(f"  ✅ 非补录指标数量：{len(non_supplement_indicators)}")
    
    if len(non_supplement_indicators) == 0:
        print("  ⚠️  未找到非补录指标")
        return
    
    # 3. 为每个指标生成四层SQL
    results = []
    total = len(non_supplement_indicators)
    refresh_context = create_source_sql_refresh_context()
    
    for idx, indicator in enumerate(non_supplement_indicators, 1):
        caliber_code = indicator.get('指标口径代码', '')
        indicator_name = indicator.get('指标口径名称', '')
        fact_table = indicator.get('事实表名称', '')
        
        print(f"  [{idx}/{total}] 处理指标：{caliber_code} - {indicator_name}")
        
        # 构建指标信息字典（与数据库查询结果格式兼容）
        caliber_info = {
            'caliber_code': caliber_code,
            'indicator_name': indicator_name,
            'fact_table': fact_table,
            'sql_middle': indicator.get('计算sql', ''),
            'calculation_type': indicator.get('计算类型')
        }
        
        # 生成各层SQL
        ads_sql = None
        dws_sql = None
        dws_measure_expr = None
        hdw_sql = None
        hdw_measure_expr = None
        ods_sql = None
        
        try:
            ads_sql = generate_ads_sql(caliber_info, extract_logic)
            if ads_sql:
                ads_sql = optimize_generated_sql_performance('ADS', ads_sql)
        except Exception as e:
            print(f"     ⚠️  ADS 层 SQL 生成失败：{e}")
        
        if fact_table:
            try:
                dws_result = generate_dws_sql(caliber_info, extract_logic, ads_sql=ads_sql)
                if dws_result:
                    dws_sql, dws_measure_expr = dws_result
                    dws_sql = optimize_generated_sql_performance('DWS', dws_sql)
                else:
                    dws_sql, dws_measure_expr = None, None
            except Exception as e:
                print(f"     ⚠️  DWS 层 SQL 生成失败：{e}")
            
            try:
                hdw_result = generate_hdw_sql(caliber_info, extract_logic, dws_measure_expr, dws_sql=dws_sql)
                if hdw_result:
                    hdw_sql, hdw_measure_expr = hdw_result
                    hdw_sql = optimize_generated_sql_performance('HDW', hdw_sql)
                else:
                    hdw_sql, hdw_measure_expr = None, None
            except Exception as e:
                print(f"     ⚠️  HDW 层 SQL 生成失败：{e}")
            
            try:
                ods_sql = generate_ods_sql(
                    caliber_info,
                    extract_logic,
                    hdw_measure_expr,
                    hdw_sql=hdw_sql,
                    refresh_context=refresh_context,
                )
                if ods_sql:
                    ods_sql = optimize_generated_sql_performance('ODS', ods_sql)
                    ods_sql = _maybe_apply_odsgen_v2(ods_sql, hdw_sql, caliber_info)
            except Exception as e:
                print(f"     ⚠️  ODS 层 SQL 生成失败：{e}")
        
        # 收集结果
        result = {
            '指标口径代码': caliber_code,
            '指标口径名称': indicator_name,
            '是否补录': indicator.get('是否补录', ''),
            '事实表名称': fact_table,
            'ADS层SQL': ads_sql if ads_sql else '',
            'DWS层SQL': dws_sql if dws_sql else '',
            'HDW层SQL': hdw_sql if hdw_sql else '',
            'ODS层SQL': ods_sql if ods_sql else '',
            '计算逻辑说明': f"指标 {caliber_code} 的四层计算SQL，从ADS层到ODS层逐层反推生成。"
        }
        results.append(result)
        
        # 进度显示
        if idx % 100 == 0:
            print(f"    已处理 {idx} 个指标...")
    
    # 4. 写入Excel文件
    try:
        df = pd.DataFrame(results)
        
        # 调整列顺序
        columns = ['指标口径代码', '指标口径名称', '是否补录', '事实表名称', 
                   'ADS层SQL', 'DWS层SQL', 'HDW层SQL', 'ODS层SQL', '计算逻辑说明']
        df = df[columns]
        
        # 写入Excel
        df.to_excel(excel_output_path, index=False, engine='openpyxl')
        print(f"  ✅ 成功生成 Excel 文件：{excel_output_path}")
        print(f"  📊 总计生成 {len(results)} 个非补录指标的四层SQL")
        
    except Exception as e:
        print(f"  ❌ 写入Excel文件失败：{e}")
        # 尝试使用openpyxl
        try:
            import openpyxl
            from openpyxl import Workbook
            
            wb = Workbook()
            ws = wb.active
            ws.title = "原子指标SQL"
            
            # 写入表头
            headers = ['指标口径代码', '指标口径名称', '是否补录', '事实表名称', 
                       'ADS层SQL', 'DWS层SQL', 'HDW层SQL', 'ODS层SQL', '计算逻辑说明']
            ws.append(headers)
            
            # 写入数据
            for result in results:
                row = [result.get(col, '') for col in headers]
                ws.append(row)
            
            # 保存文件
            wb.save(excel_output_path)
            print(f"  ✅ 使用openpyxl成功生成 Excel 文件：{excel_output_path}")
            
        except Exception as e2:
            print(f"  ❌ openpyxl也失败：{e2}")
            # 最后尝试使用CSV格式
            try:
                csv_path = excel_output_path.replace('.xlsx', '.csv').replace('.xls', '.csv')
                df.to_csv(csv_path, index=False, encoding='utf-8-sig')
                print(f"  ✅ 生成CSV文件：{csv_path}")
            except Exception as e3:
                print(f"  ❌ 所有输出方式均失败：{e3}")


def main():
    parser = argparse.ArgumentParser(
        description='指标 SQL 生成器 - 支持智能模式匹配',
        epilog="""
搜索优化说明：
  • 当指标代码包含下划线(_)时：执行精确匹配查询
  • 当指标代码不包含下划线时：自动扩展搜索模式为[代码]_*，匹配所有相关指标
  • 示例：HSI03012564 会自动匹配 HSI03012564_1、HSI03012564_2 等
        """
    )
    parser.add_argument('--caliber-code', required=False, help='指标口径代码。若不包含下划线，则自动匹配所有[代码]_*格式的指标')
    parser.add_argument('--generate-extract-standard', action='store_true', help='从数据库导出所有表的抽取逻辑快照（默认生成不读取快照）')
    parser.add_argument('--host', default=DEFAULT_METADATA_DB_CONNECTION['host'], help='数据库主机')
    parser.add_argument('--port', default=DEFAULT_METADATA_DB_CONNECTION['port'], help='数据库端口')
    parser.add_argument('--user', default=DEFAULT_METADATA_DB_CONNECTION['user'], help='数据库用户')
    parser.add_argument('--password', default=DEFAULT_METADATA_DB_CONNECTION['password'], help='数据库密码')
    parser.add_argument('--database', default=DEFAULT_METADATA_DB_CONNECTION['database'], help='数据库名')
    parser.add_argument('--schema', default=DEFAULT_METADATA_DB_CONNECTION['schema'], help='ODR schema，默认 odr60')
    parser.add_argument('--output', '-o', help='输出文件路径')
    parser.add_argument('--export-indicators', action='store_true', help='导出指标清单为JSON格式')
    parser.add_argument('--use-extract-standard', action='store_true', help='兼容旧参数；当前始终实时从数据库读取标准抽取逻辑')
    parser.add_argument('--batch-all', action='store_true', help='批量生成所有非补录原子指标的四层SQL到Excel文件')
    parser.add_argument('--excel-output', help='Excel输出文件路径（默认：atomic-indicators-sql.xlsx）')
    parser.add_argument('--atomic-dependency-input', help='当前工具导入或生成的“画布指标清单-原子指标.xlsx”路径')
    parser.add_argument('--atomic-dependency-output', default=os.path.join(BASE_DIR, '画布原子指标依赖表.xlsx'), help='原子指标依赖表输出路径')
    parser.add_argument('--atomic-dependency-sheet', default='原子指标清单', help='原子指标 Excel 工作表名称')
    parser.add_argument('--atomic-sql-input', help='当前工具导入或生成的“画布指标清单-原子指标.xlsx”路径，用于批量生成每个原子指标四端 SQL 文件')
    parser.add_argument('--atomic-sql-output-dir', default=os.path.join(BASE_DIR, '..', 'output', 'atomic-four-end-sql'), help='原子指标四端 SQL 文件输出目录')
    parser.add_argument('--atomic-sql-summary-output', help='原子指标四端 SQL 批量生成状态 Excel 输出路径')
    parser.add_argument('--atomic-sql-sheet', default='原子指标清单', help='原子指标 Excel 工作表名称')
    parser.add_argument('--caliber-codes', default='', help='批量生成时只处理这些指标口径代码，多个代码用逗号分隔')
    parser.add_argument('--app-indicator-config', default=APP_INDICATOR_CONFIG_PATH, help='本技能 appIndicator 表清单配置文件路径')
    parser.add_argument('--metadata-db-config', default='', help='ODR 元数据 PostgreSQL 配置文件路径，用于查询 app_indicator 等指标相关表')
    parser.add_argument('--disable-metadata-db', action='store_true', help='当前环境未启用 ODR 元数据直连；禁止回退内置 127.0.0.1:5432 默认连接')
    parser.add_argument('--indicator-definition-source', choices=['auto', 'api', 'db'], default='auto', help='指标定义读取来源：auto=ODR 不可用时自动回退运营决策 API；db=仅 ODR；api=优先 getIndicatorCaliberDefinition 接口')
    parser.add_argument('--source-sql-dir', default=DEFAULT_SOURCE_SQL_DIR, help='统一 source_sql 缓存目录；BI 抽取逻辑和 DF HDW 脚本都写入该目录')
    parser.add_argument('--extract-logic-cache', default='', help='已解析 appIndicator 抽取逻辑快照路径；不传时使用 source_sql_dir/app_indicator_extract_logic.json')
    parser.add_argument('--refresh-extract-logic', action='store_true', help='忽略现有抽取逻辑快照，重新解析 appIndicator 并覆盖缓存')
    parser.add_argument('--never-refresh-source-sql', action='store_true', help='生成时只使用现有 source_sql 缓存，缺失依赖时跳过自动刷新')
    parser.add_argument('--datafactory-org-id', default='', help='当前机构 org_id；按 DF 作业清单推断父作业时只使用该机构关系')
    parser.add_argument('--disable-sql-performance-optimization', action='store_true', help='关闭每层生成后的 SQL 性能优化步骤')
    
    args = parser.parse_args()
    
    print("📊 指标 SQL 生成器\n")
    
    # 1. 创建数据库配置
    global CURRENT_DB_CONFIG
    db_config = {
        'host': args.host,
        'port': args.port,
        'user': args.user,
        'password': args.password,
        'database': args.database,
        'schema': args.schema,
        'metadata_db_config': args.metadata_db_config,
        'metadata_db_disabled': args.disable_metadata_db,
        'app_indicator_config': args.app_indicator_config,
        'indicator_definition_source': args.indicator_definition_source,
        'source_sql_dir': args.source_sql_dir,
        'extract_logic_cache': args.extract_logic_cache,
        'refresh_extract_logic': args.refresh_extract_logic,
        'never_refresh_source_sql': args.never_refresh_source_sql,
        'datafactory_org_id': args.datafactory_org_id,
        'optimize_generated_sql': not args.disable_sql_performance_optimization,
    }
    CURRENT_DB_CONFIG = dict(db_config)
    
    # 2. 检查模式：生成抽取逻辑、导出指标清单或生成指标SQL
    if args.export_indicators:
        print("📋 导出指标清单为JSON格式...")
        try:
            export_indicators_from_db(db_config, args.output)
            print("✅ 指标清单导出完成")
        except Exception as e:
            print(f"❌ 导出失败：{e}")
        return
    
    if args.generate_extract_standard:
        print("🔄 生成所有表的抽取逻辑文件...")
        try:
            generate_extract_standard_from_db(db_config)
            print(f"✅ 抽取逻辑文件已生成：{EXTRACT_STANDARD_JSON}")
        except Exception as e:
            print(f"❌ 生成失败：{e}")
        return

    if args.atomic_dependency_input:
        print("📋 生成画布原子指标依赖表...")
        extract_logic = load_extract_logic(db_config)
        try:
            rows = generate_atomic_dependency_table(
                args.atomic_dependency_input,
                args.atomic_dependency_output,
                extract_logic,
                sheet_name=args.atomic_dependency_sheet,
            )
            print(f"✅ 已生成 {len(rows)} 个原子指标的依赖表清单：{args.atomic_dependency_output}")
        except Exception as e:
            print(f"❌ 原子指标依赖表生成失败：{e}")
        return

    if args.atomic_sql_input:
        print("📋 批量生成画布原子指标四端 SQL 文件...")
        extract_logic = load_extract_logic_for_atomic_sql_batch(db_config)
        summary_output = args.atomic_sql_summary_output or os.path.join(args.atomic_sql_output_dir, '四端脚本生成状态.xlsx')
        try:
            rows = generate_atomic_indicator_sql_files(
                args.atomic_sql_input,
                args.atomic_sql_output_dir,
                db_config,
                extract_logic,
                sheet_name=args.atomic_sql_sheet,
                requested_caliber_codes=args.caliber_codes,
            )
            save_atomic_sql_generation_summary(rows, summary_output)
            print(f"✅ 已处理 {len(rows)} 个原子指标 SQL 文件：{args.atomic_sql_output_dir}")
            print(f"✅ 生成状态已保存到：{summary_output}")
        except Exception as e:
            print(f"❌ 原子指标四端 SQL 批量生成失败：{e}")
            sys.exit(1)
        return
    
    # 3. 批量生成所有非补录原子指标到Excel
    if args.batch_all:
        print("📊 批量生成所有非补录原子指标的四层SQL到Excel...")
        # 加载抽取逻辑
        extract_logic = load_extract_logic(db_config)
        # 确定Excel输出路径
        excel_output = args.excel_output or os.path.join(BASE_DIR, 'atomic-indicators-sql.xlsx')
        try:
            generate_all_indicators_sql_to_excel(db_config, extract_logic, excel_output)
            print(f"✅ 批量生成完成，结果已保存到：{excel_output}")
        except Exception as e:
            print(f"❌ 批量生成失败：{e}")
        return
    
    # 4. 生成单个指标SQL模式
    if not args.caliber_code:
        print("❌ 请提供指标口径代码（--caliber-code）或使用 --generate-extract-standard 生成抽取逻辑文件或 --batch-all 批量生成")
        return
    
    # 4. 加载抽取逻辑；刷新模式下只取缓存基线，当前指标依赖链随后强制刷新
    if db_config.get('refresh_extract_logic'):
        extract_logic = load_cached_extract_logic_for_scoped_refresh(db_config)
    else:
        extract_logic = load_extract_logic(db_config)
    
    # 5. 查询指标信息
    print(f"\n正在查询指标 {args.caliber_code}...")
    try:
        indicators = load_indicator_caliber_definition(args.caliber_code, db_config)
    except ValueError as e:
        print(f"  ❌ 指标代码格式错误: {e}")
        return
    
    if not indicators:
        print(f"  ❌ 未找到指标：{args.caliber_code}")
        return
    
    # 显示匹配结果
    if len(indicators) == 1:
        print(f"  ✅ 找到 1 个匹配指标")
    else:
        print(f"  ✅ 找到 {len(indicators)} 个匹配指标")
        print("  匹配的指标列表:")
        for i, indicator in enumerate(indicators, 1):
            print(f"    {i}. {indicator['caliber_code']} - {indicator['indicator_name']}")
    
    # 为每个匹配的指标生成SQL
    for idx, indicator in enumerate(indicators):
        if len(indicators) > 1:
            print(f"\n  --- 正在处理第 {idx+1} 个指标: {indicator['caliber_code']} ---")
        
        print(f"  ✅ 指标名称：{indicator['indicator_name']}")
        print(f"  ✅ 事实表：{indicator['fact_table']}")

        ensure_app_indicator_logic_for_indicator(
            indicator,
            extract_logic,
            config_path=(db_config or {}).get('app_indicator_config') or APP_INDICATOR_CONFIG_PATH,
            cache_path=resolve_app_indicator_extract_logic_cache(db_config),
            force_refresh=should_refresh_source_sql(db_config),
        )
        
        # 6. 生成各层 SQL
        print("  正在生成各层 SQL...")
        result = generate_single_indicator_four_end_sql(indicator, extract_logic)
        ads_sql = result.get('ads_sql')
        dws_sql = result.get('dws_sql')
        hdw_sql = result.get('hdw_sql')
        ods_sql = result.get('ods_sql')
        layer_errors = result.get('layer_errors') or {}
        layer_skips = result.get('layer_skips') or {}

        for layer, sql in (
            ('ADS', ads_sql),
            ('DWS', dws_sql),
            ('HDW', hdw_sql),
            ('ODS', ods_sql),
        ):
            if sql:
                print(f"    ✅ {layer} 层 SQL 已生成")
            elif layer in layer_skips:
                print(f"    ℹ️  {layer} 层 SQL 无需生成：{layer_skips[layer]}")
            elif layer in layer_errors:
                print(f"    ⚠️  {layer} 层 SQL 生成失败：{layer_errors[layer]}")

        # 构建输出内容
        output = build_four_end_sql_output(
            indicator,
            args.database,
            ads_sql=ads_sql,
            dws_sql=dws_sql,
            hdw_sql=hdw_sql,
            ods_sql=ods_sql,
        )
        
        # 确定输出文件路径
        output_file = None
        if args.output:
            if len(indicators) == 1:
                output_file = args.output
            else:
                # 多个指标时，使用原始输出文件名作为前缀
                base_name, ext = os.path.splitext(args.output)
                output_file = f"{base_name}_{indicator['caliber_code']}{ext}"
        
        if output_file:
            with open(output_file, 'w', encoding='utf-8') as f:
                f.write(output)
            print(f"\n    ✅ SQL 已保存到：{output_file}")
        else:
            print("\n" + output)


if __name__ == '__main__':
    main()
