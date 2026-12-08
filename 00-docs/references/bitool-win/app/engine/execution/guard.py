"""只读执行门禁：从 scripts/regenerate_failed_ods_sql.py 上移的公共实现。

P0 约束：
- 只允许单条顶层 SELECT 或只读 WITH ... SELECT；
- 拒绝 DDL/DML/SELECT INTO/多语句/行锁/危险函数；
- 执行层负责设置 READ ONLY 事务与 statement_timeout。

规则变更时必须同步 scripts/regenerate_failed_ods_sql.py 并跑
tests/test_execution_guard.py 的对照用例。
"""

from __future__ import annotations

import re


class ReadOnlyViolation(ValueError):
    """SQL 未通过只读门禁。"""


READ_ONLY_FORBIDDEN_KEYWORDS = {
    "ALTER",
    "ANALYZE",
    "BEGIN",
    "CALL",
    "CLUSTER",
    "COMMIT",
    "COPY",
    "CREATE",
    "DEALLOCATE",
    "DELETE",
    "DISCARD",
    "DO",
    "DROP",
    "EXECUTE",
    "GRANT",
    "INSERT",
    "LISTEN",
    "LOCK",
    "MERGE",
    "NOTIFY",
    "PREPARE",
    "REFRESH",
    "REINDEX",
    "RELEASE",
    "RESET",
    "REVOKE",
    "ROLLBACK",
    "SAVEPOINT",
    "SET",
    "START",
    "TRUNCATE",
    "UNLISTEN",
    "UPDATE",
    "VACUUM",
}
READ_ONLY_FORBIDDEN_FUNCTIONS = {
    "copy",
    "copy_from",
    "copy_to",
    "dblink",
    "dblink_exec",
    "lo_export",
    "lo_import",
    "notify",
    "pg_cancel_backend",
    "pg_notify",
    "pg_read_binary_file",
    "pg_read_file",
    "pg_sleep",
    "pg_terminate_backend",
    "set_config",
}
READ_ONLY_FORBIDDEN_FUNCTION_PREFIXES = ("dblink_", "pg_copy_")
SNAPSHOT_DATE_FIELDS = (
    "STAT_DATE_AT",
    "SNAPSHOT_AT",
    "REC_DATE",
    "ETL_DATE",
    "BIZ_DATE",
)
RESUME_TERMINAL_STATUSES = {
    "committed",
    "exact_match_committed",
    "logic_approved_committed",
    "failed_hdw_execute",
    "failed_ods_execute",
    "failed_value_mismatch",
    "failed_zero_evidence",
    "skipped_preflight",
}


def _scan_sql_structure(sql: str, *, preserve_quoted_identifiers: bool) -> str:
    """词法级屏蔽 SQL 字面量与注释，可选保留双引号标识符。

    PostgreSQL ``E'...'`` 使用反斜杠转义；普通单引号字符串使用
    双写单引号，美元引号按完整 tag 收尾。返回文本与原 SQL 等长，
    因此后续结构正则不会扫到字符串/注释中的伪 FROM、函数或分号。
    """

    text = sql or ""
    structure = list(text)

    def blank(start: int, end: int) -> None:
        for pos in range(start, min(end, len(text))):
            structure[pos] = " "

    index = 0
    while index < len(text):
        if text.startswith("--", index):
            end = text.find("\n", index + 2)
            end = len(text) if end < 0 else end
            blank(index, end)
            index = end
            continue
        if text.startswith("/*", index):
            depth = 1
            end = index + 2
            while end < len(text) and depth:
                if text.startswith("/*", end):
                    depth += 1
                    end += 2
                elif text.startswith("*/", end):
                    depth -= 1
                    end += 2
                else:
                    end += 1
            blank(index, end)
            index = end
            continue
        if (
            text[index] in {"E", "e"}
            and index + 1 < len(text)
            and text[index + 1] == "'"
            and (index == 0 or not re.match(r"[A-Za-z0-9_$]", text[index - 1]))
        ):
            end = index + 2
            while end < len(text):
                if text[end] == "\\":
                    end = min(end + 2, len(text))
                    continue
                if text[end] == "'":
                    if end + 1 < len(text) and text[end + 1] == "'":
                        end += 2
                        continue
                    end += 1
                    break
                end += 1
            blank(index, end)
            index = end
            continue
        if text[index] == "'":
            end = index + 1
            while end < len(text):
                if text[end] == "'":
                    if end + 1 < len(text) and text[end + 1] == "'":
                        end += 2
                        continue
                    end += 1
                    break
                end += 1
            blank(index, end)
            index = end
            continue
        if text[index] == '"':
            end = index + 1
            while end < len(text):
                if text[end] == '"':
                    if end + 1 < len(text) and text[end + 1] == '"':
                        if preserve_quoted_identifiers:
                            structure[end + 1] = " "
                        end += 2
                        continue
                    end += 1
                    break
                end += 1
            if preserve_quoted_identifiers:
                structure[index] = " "
                if end <= len(text):
                    structure[end - 1] = " "
            else:
                blank(index, end)
            index = end
            continue
        if text[index] == "$":
            tag_match = re.match(r"\$[A-Za-z_][A-Za-z0-9_]*\$|\$\$", text[index:])
            if tag_match:
                tag = tag_match.group(0)
                end = text.find(tag, index + len(tag))
                end = len(text) if end < 0 else end + len(tag)
                blank(index, end)
                index = end
                continue
        index += 1
    return "".join(structure)


def _mask_sql_literals_and_comments(sql: str) -> str:
    """保留 SQL 结构位置，屏蔽字符串、标识符和注释里的伪关键字/分号。"""

    return _scan_sql_structure(sql, preserve_quoted_identifiers=False)


def _sql_structure_with_quoted_identifiers(sql: str) -> str:
    """移除值字面量/注释，但保留并规范化双引号标识符。"""

    return _scan_sql_structure(sql, preserve_quoted_identifiers=True)


def sql_function_calls(sql: str) -> set[str]:
    """按标识符调用形态提取函数名，不扫描字符串或注释内容。"""

    structure = _sql_structure_with_quoted_identifiers(sql)
    pattern = re.compile(
        r"(?i)(?<![A-Za-z0-9_$])"
        r"(?:[A-Za-z_][A-Za-z0-9_$]*\s*\.\s*)*"
        r"([A-Za-z_][A-Za-z0-9_$]*)\s*\("
    )
    return {match.group(1).lower() for match in pattern.finditer(structure)}


def forbidden_function_calls(sql: str) -> list[str]:
    calls = sql_function_calls(sql)
    return sorted(
        name
        for name in calls
        if name in READ_ONLY_FORBIDDEN_FUNCTIONS
        or any(name.startswith(prefix) for prefix in READ_ONLY_FORBIDDEN_FUNCTION_PREFIXES)
    )


def validate_single_read_only_statement(sql: str) -> None:
    """硬门禁：仅允许单条顶层 SELECT 或只读 WITH ... SELECT。"""

    masked = _mask_sql_literals_and_comments(sql)
    semicolons = [match.start() for match in re.finditer(r";", masked)]
    if len(semicolons) > 1:
        raise ValueError("只读门禁拒绝多语句 SQL")
    if semicolons and masked[semicolons[0] + 1 :].strip():
        raise ValueError("只读门禁拒绝多语句 SQL")
    statement = masked[: semicolons[0] if semicolons else len(masked)].strip()
    first_keyword = re.match(r"([A-Za-z_][A-Za-z0-9_]*)", statement)
    if not first_keyword or first_keyword.group(1).upper() not in {"SELECT", "WITH"}:
        raise ValueError("只读门禁仅允许 SELECT 或 WITH ... SELECT")
    depth = 0
    top_level_words: list[str] = []
    cursor = 0
    while cursor < len(statement):
        if statement[cursor] == "(":
            depth += 1
            cursor += 1
            continue
        if statement[cursor] == ")":
            depth = max(0, depth - 1)
            cursor += 1
            continue
        word = re.match(r"[A-Za-z_][A-Za-z0-9_]*", statement[cursor:])
        if word:
            if depth == 0:
                top_level_words.append(word.group(0).upper())
            cursor += len(word.group(0))
            continue
        cursor += 1
    if first_keyword.group(1).upper() == "WITH" and "SELECT" not in top_level_words[1:]:
        raise ValueError("只读门禁要求 WITH 的最终语句为 SELECT")
    forbidden_functions = forbidden_function_calls(sql)
    if forbidden_functions:
        raise ValueError("只读门禁发现高风险函数调用: " + ", ".join(forbidden_functions))
    tokens = {token.upper() for token in re.findall(r"\b[A-Za-z_][A-Za-z0-9_]*\b", statement)}
    forbidden = sorted(tokens & READ_ONLY_FORBIDDEN_KEYWORDS)
    if forbidden:
        raise ValueError("只读门禁发现禁止关键字: " + ", ".join(forbidden))
    if re.search(r"(?is)\bSELECT\b.*\bINTO\b", statement):
        raise ValueError("只读门禁拒绝 SELECT INTO")
    if re.search(r"(?is)\bFOR\s+(?:UPDATE|SHARE|NO\s+KEY\s+UPDATE|KEY\s+SHARE)\b", statement):
        raise ValueError("只读门禁拒绝行锁 SELECT")


def ensure_read_only(sql: str) -> str:
    """校验并返回原 SQL；失败抛 ReadOnlyViolation。"""
    try:
        validate_single_read_only_statement(sql)
    except ValueError as exc:
        raise ReadOnlyViolation(str(exc)) from exc
    return sql
