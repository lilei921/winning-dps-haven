from __future__ import annotations

import re
from bisect import bisect_right
from collections import defaultdict
from io import BytesIO
from typing import Any, Iterable


LAYERS = ("ADS", "DWS", "HDW", "ODS")
MAX_DEPENDENCY_CSV_ROWS = 5000
MAX_DEPENDENCY_SQL_LENGTH = 2_000_000
MAX_DEPENDENCY_EXPORT_ROWS = 10_000
MAX_DEPENDENCY_SEARCH_LENGTH = 500

_IDENTIFIER_PART = r'(?:"[^"]+"|`[^`]+`|\[[^\]]+\]|\#[A-Za-z_][A-Za-z0-9_@$#]*|[A-Za-z_][A-Za-z0-9_@$#]*)'
_QUALIFIED_IDENTIFIER = rf'{_IDENTIFIER_PART}(?:\s*\.\s*{_IDENTIFIER_PART}){{0,2}}'
_TABLE_ALIAS_STOP_WORDS = (
    r'AS|SELECT|FROM|JOIN|ON|WHERE|GROUP|ORDER|HAVING|UNION|LEFT|RIGHT|FULL|INNER|CROSS|OUTER|'
    r'NATURAL|LATERAL|APPLY|USING|PIVOT|UNPIVOT|INTO|RETURNING|SET|VALUES|WHEN|THEN|ELSE|END|FOR|'
    r'LIMIT|OFFSET|FETCH|QUALIFY|WINDOW|CONNECT|START|MODEL|MATCH_RECOGNIZE|WITH'
)
_TABLE_PATTERN = re.compile(
    rf'\b(?:FROM|JOIN)\s+({_QUALIFIED_IDENTIFIER})'
    rf'(?:\s+(?:AS\s+)?(?!(?:{_TABLE_ALIAS_STOP_WORDS})\b)({_IDENTIFIER_PART}))?',
    re.I,
)
_QUALIFIED_FIELD_PATTERN = re.compile(rf'({_IDENTIFIER_PART}(?:\s*\.\s*{_IDENTIFIER_PART}){{0,1}})\s*\.\s*({_IDENTIFIER_PART}|\*)', re.I)
_CTE_PATTERN = re.compile(rf'(?:\bWITH|,)\s*({_IDENTIFIER_PART})(?:\s*\([^)]*\))?\s+AS\s*\(', re.I)

_SQL_KEYWORDS = {
    "all", "and", "as", "asc", "between", "by", "case", "cast", "coalesce", "count",
    "cross", "date", "delete", "desc", "distinct", "else", "end", "exists", "extract",
    "false", "from", "full", "group", "having", "in", "inner", "insert", "interval", "into",
    "is", "join", "left", "like", "limit", "max", "min", "not", "null", "on", "or", "order",
    "outer", "over", "partition", "right", "row_number", "select", "sum", "then", "true", "union",
    "update", "values", "when", "where", "with", "numeric", "decimal", "integer", "bigint",
    "varchar", "text", "timestamp", "nulls", "first", "last", "current_date", "current_timestamp",
    "day", "dayofyear", "weekday", "week", "month", "quarter", "year", "hour", "minute",
    "second", "millisecond", "microsecond", "nanosecond", "iso_week", "iso_year", "for",
    "top", "nolock", "offset", "rows", "fetch", "next", "only",
    "using", "natural", "lateral", "apply", "pivot", "unpivot", "returning", "qualify", "window",
}


def _unquote_identifier(value: str) -> str:
    text = str(value or "").strip()
    if len(text) >= 2 and ((text[0], text[-1]) in {("\"", "\""), ("`", "`"), ("[", "]")}):
        return text[1:-1]
    return text


def _identifier_parts(value: str) -> list[str]:
    return [_unquote_identifier(part) for part in re.split(r"\s*\.\s*", str(value or "").strip()) if part.strip()]


def _canonical_identifier(value: str) -> str:
    return ".".join(_identifier_parts(value))


def _strip_sql_noise(sql: str, *, include_identifier_spans: bool = False):
    """Blank literals/comments in one pass while preserving offsets and newlines.

    Double quotes, backticks, and brackets are retained because they quote SQL
    identifiers. Their spans are returned to the parser so syntax words inside a
    quoted identifier are never mistaken for SQL clauses.
    """
    text = str(sql or "")
    output = list(text)
    identifier_spans: list[tuple[int, int]] = []
    length = len(text)

    def blank(start: int, end: int) -> None:
        for position in range(start, end):
            if output[position] not in {"\r", "\n"}:
                output[position] = " "

    index = 0
    line_start = True
    while index < length:
        char = text[index]
        if char in "\r\n":
            line_start = True
            index += 1
            continue
        if char.isspace():
            index += 1
            continue

        if text.startswith("--", index):
            end = index + 2
            while end < length and text[end] not in "\r\n":
                end += 1
            blank(index, end)
            index = end
            continue
        if text.startswith("/*", index):
            end_marker = text.find("*/", index + 2)
            end = length if end_marker < 0 else end_marker + 2
            blank(index, end)
            line_start = end > index and text[end - 1] in "\r\n"
            index = end
            continue
        if char == "#":
            cursor = index - 1
            while cursor >= 0 and text[cursor].isspace():
                cursor -= 1
            previous_nonspace = text[cursor] if cursor >= 0 else ""
            word_end = cursor + 1
            while cursor >= 0 and (text[cursor].isalpha() or text[cursor] == "_"):
                cursor -= 1
            previous_word = text[cursor + 1 : word_end].casefold()
            sql_server_temp = previous_word in {
                "select", "from", "join", "update", "into", "delete", "where", "on",
                "and", "or", "by", "set", "exists", "as",
            } or previous_nonspace in {",", "(", "=", "+", "-", "*", "/"}
            mysql_comment = not sql_server_temp
            if mysql_comment:
                end = index + 1
                while end < length and text[end] not in "\r\n":
                    end += 1
                blank(index, end)
                index = end
                continue
        if char == "'":
            end = index + 1
            while end < length:
                if text[end] == "'":
                    if end + 1 < length and text[end + 1] == "'":
                        end += 2
                        continue
                    end += 1
                    break
                if text[end] == "\\" and end + 1 < length:
                    end += 2
                else:
                    end += 1
            blank(index, end)
            index = end
            line_start = False
            continue
        if char == "$":
            delimiter_match = re.match(r"\$[A-Za-z_][A-Za-z0-9_]*\$|\$\$", text[index:])
            if delimiter_match:
                delimiter = delimiter_match.group(0)
                close = text.find(delimiter, index + len(delimiter))
                end = length if close < 0 else close + len(delimiter)
                blank(index, end)
                index = end
                line_start = False
                continue
        if char in {'"', "`", "["}:
            closing = "]" if char == "[" else char
            end = index + 1
            while end < length:
                if text[end] == closing:
                    if end + 1 < length and text[end + 1] == closing:
                        end += 2
                        continue
                    end += 1
                    break
                end += 1
            identifier_spans.append((index, end))
            index = end
            line_start = False
            continue
        line_start = False
        index += 1

    cleaned = "".join(output)
    return (cleaned, identifier_spans) if include_identifier_spans else cleaned


def _alias_key(value: str) -> str:
    return _unquote_identifier(value).casefold()


def _build_span_checker(excluded_spans: list[tuple[int, int]]):
    spans = sorted(excluded_spans)
    span_starts = [span[0] for span in spans]

    def contains(start: int, end: int) -> bool:
        index = bisect_right(span_starts, start) - 1
        return index >= 0 and spans[index][0] <= start and end <= spans[index][1]

    return contains


def _scope_index(
    sql: str,
    ignored_spans: Iterable[tuple[int, int]] = (),
) -> tuple[list[int], dict[int, int | None], dict[int, int]]:
    scope_ids: list[int] = []
    stack: list[int] = [0]
    parents: dict[int, int | None] = {0: None}
    openers: dict[int, int] = {}
    next_scope = 1
    spans = sorted(ignored_spans)
    span_index = 0
    for index, char in enumerate(sql):
        scope_ids.append(stack[-1])
        while span_index < len(spans) and index >= spans[span_index][1]:
            span_index += 1
        if span_index < len(spans) and spans[span_index][0] <= index < spans[span_index][1]:
            continue
        if char == "(":
            parents[next_scope] = stack[-1]
            openers[next_scope] = index
            stack.append(next_scope)
            next_scope += 1
        elif char == ")" and len(stack) > 1:
            stack.pop()
    scope_ids.append(stack[-1])
    return scope_ids, parents, openers


def _comma_table_references(
    sql: str,
    scope_ids: list[int],
    ignored_from_scopes: set[int],
    syntax_excluded,
) -> list[tuple[str, str, int, tuple[int, int]]]:
    results: list[tuple[str, str, int, tuple[int, int]]] = []
    active_from: dict[int, bool] = defaultdict(bool)
    event_pattern = re.compile(r"\bFROM\b|\b(?:WHERE|HAVING|UNION|LIMIT)\b|\b(?:GROUP|ORDER)\s+BY\b|;|,", re.I)
    after_comma = re.compile(
        rf'\s*({_QUALIFIED_IDENTIFIER})'
        rf'(?:\s+(?:AS\s+)?(?!(?:{_TABLE_ALIAS_STOP_WORDS})\b)({_IDENTIFIER_PART}))?',
        re.I,
    )
    for event in event_pattern.finditer(sql):
        if syntax_excluded(event.start(), event.end()):
            continue
        scope = scope_ids[event.start()]
        token = event.group(0).strip().upper()
        if token == "FROM":
            active_from[scope] = scope not in ignored_from_scopes
        elif token in {"WHERE", "HAVING", "UNION", "LIMIT", "GROUP BY", "ORDER BY", ";"}:
            active_from[scope] = False
        elif token == "," and active_from[scope]:
            match = after_comma.match(sql, event.end())
            if not match or scope_ids[match.start(1)] != scope:
                continue
            results.append((match.group(1), match.group(2) or "", scope, match.span(1)))
    return results


def _unqualified_candidates(
    sql: str,
    aliases: set[str],
    ctes: set[str],
    excluded_spans: list[tuple[int, int]],
) -> list[tuple[str, int]]:
    """Return only plausible unqualified references; callers decide if resolvable.

    This deliberately favors omissions over false lineage. It excludes identifiers
    used as aliases, function names, qualified names, table names, and SQL syntax.
    """
    candidates: list[tuple[str, int]] = []
    excluded = _build_span_checker(excluded_spans)

    for match in re.finditer(_IDENTIFIER_PART, sql):
        if excluded(match.start(), match.end()):
            continue
        raw = match.group(0)
        value = _unquote_identifier(raw)
        key = value.casefold()
        before = sql[max(0, match.start() - 32) : match.start()].rstrip()
        after = sql[match.end() : match.end() + 32].lstrip()
        if key in _SQL_KEYWORDS or key in aliases or key in ctes:
            continue
        if len(value) == 1 or re.match(r"^\d", value):
            continue
        if before.endswith(".") or after.startswith(".") or after.startswith("("):
            continue
        if re.search(r"\b(?:FROM|JOIN|AS)\s*$", before, re.I):
            continue
        candidates.append((value, match.start()))
    return candidates


def parse_sql_dependencies(sql: Any) -> dict[str, Any]:
    raw_sql = str(sql or "").strip()
    if not raw_sql:
        return {"status": "absent", "tables": [], "unresolved": [{"kind": "absent_sql", "message": "该层未保存 SQL"}]}
    if len(raw_sql) > MAX_DEPENDENCY_SQL_LENGTH:
        raise ValueError(f"单层 SQL 长度超过限制（最大 {MAX_DEPENDENCY_SQL_LENGTH} 字符）")

    cleaned, quoted_identifier_spans = _strip_sql_noise(raw_sql, include_identifier_spans=True)
    syntax_excluded = _build_span_checker(quoted_identifier_spans)
    scope_ids, scope_parents, scope_openers = _scope_index(cleaned, quoted_identifier_spans)

    non_table_from_scopes: set[int] = set()
    for scope, opener in scope_openers.items():
        prefix = cleaned[max(0, opener - 80) : opener]
        function_match = re.search(rf'({_QUALIFIED_IDENTIFIER})\s*$', prefix, re.I)
        function_name = _identifier_parts(function_match.group(1))[-1].casefold() if function_match else ""
        if function_name in {"extract", "trim", "substring"}:
            non_table_from_scopes.add(scope)
    ctes = {
        _alias_key(match.group(1))
        for match in _CTE_PATTERN.finditer(cleaned)
        if not syntax_excluded(match.start(), match.start() + 1)
    }
    tables: list[dict[str, Any]] = []
    table_by_key: dict[str, dict[str, Any]] = {}
    alias_to_tables: dict[str, list[tuple[int, str]]] = defaultdict(list)
    tables_by_scope: dict[int, set[str]] = defaultdict(set)
    table_reference_spans: list[tuple[int, int]] = []
    unresolved: list[dict[str, str]] = []
    direct_references = []
    for match in _TABLE_PATTERN.finditer(cleaned):
        if syntax_excluded(match.start(), match.start() + 1):
            continue
        scope = scope_ids[match.start(1)]
        if scope in non_table_from_scopes:
            continue
        direct_references.append((match.group(1), match.group(2) or "", scope, match.span(1)))
    references = [
        *direct_references,
        *_comma_table_references(cleaned, scope_ids, non_table_from_scopes, syntax_excluded),
    ]
    reference_seen: set[tuple[int, str, int]] = set()
    for raw_table, raw_alias, scope, span in sorted(references, key=lambda item: item[3][0]):
        table_name = _canonical_identifier(raw_table)
        table_key = table_name.casefold()
        signature = (scope, table_key, span[0])
        if signature in reference_seen:
            continue
        reference_seen.add(signature)
        source_tail = cleaned[span[1] :].lstrip()
        if source_tail.startswith("(") and not re.match(r"^\(\s*NOLOCK\b", source_tail, re.I):
            unresolved.append({
                "kind": "table_function_source",
                "reference": table_name,
                "message": f"函数型数据源 {table_name} 无法证明为物理表，未纳入表依赖",
            })
            table_reference_spans.append(span)
            continue
        if not table_name or table_key in ctes:
            continue
        table_reference_spans.append(span)
        if table_key not in table_by_key:
            item = {"name": table_name, "fields": []}
            table_by_key[table_key] = item
            tables.append(item)
        tables_by_scope[scope].add(table_key)
        alias = _unquote_identifier(raw_alias)
        if alias and alias.casefold() not in _SQL_KEYWORDS:
            alias_to_tables[_alias_key(alias)].append((scope, table_key))
        alias_to_tables[_alias_key(_identifier_parts(table_name)[-1])].append((scope, table_key))
        alias_to_tables[table_key].append((scope, table_key))

    derived_aliases: set[tuple[int, str]] = set()
    scalar_output_aliases: set[str] = set()
    for match in re.finditer(rf'\)\s+(?:AS\s+)?({_IDENTIFIER_PART})(?=\s*(?:,|FROM|JOIN|ON|WHERE|GROUP|ORDER|HAVING|LIMIT|UNION|;|$))', cleaned, re.I):
        close_position = match.start()
        close_scope = scope_ids[close_position]
        opener = scope_openers.get(close_scope, -1)
        inner_head = cleaned[opener + 1 : close_position].lstrip() if opener >= 0 else ""
        alias = _alias_key(match.group(1))
        if re.match(r"^(?:SELECT|WITH)\b", inner_head, re.I):
            derived_aliases.add((scope_ids[match.start(1)], alias))
        elif alias not in _SQL_KEYWORDS:
            scalar_output_aliases.add(alias)

    field_seen: dict[str, set[str]] = defaultdict(set)
    qualified_field_spans: list[tuple[int, int]] = []
    inside_table_reference = _build_span_checker(table_reference_spans)
    qualified_matches = []
    for match in _QUALIFIED_FIELD_PATTERN.finditer(cleaned):
        if inside_table_reference(match.start(), match.end()):
            continue
        if cleaned[match.end() :].lstrip().startswith("("):
            continue
        qualified_field_spans.append(match.span())
        qualifier = _canonical_identifier(match.group(1))
        field = _unquote_identifier(match.group(2))
        if field == "*":
            continue
        qualified_matches.append((match, qualifier, field, scope_ids[match.start()]))

    # Precompute nearest visible tables/derived-source state once per scope.
    # Scope ids are allocated parent-first, so this is linear in scope count.
    derived_scopes = {scope for scope, _alias in derived_aliases}
    scope_visibility: dict[int, tuple[frozenset[str], bool]] = {}
    for scope in range(len(scope_parents)):
        local_tables = tables_by_scope.get(scope, set())
        local_derived = scope in derived_scopes
        parent = scope_parents.get(scope)
        if local_tables or local_derived or parent is None:
            scope_visibility[scope] = (frozenset(local_tables), local_derived)
        else:
            scope_visibility[scope] = scope_visibility[parent]

    # Resolve every qualifier in one tree traversal with active scoped alias
    # definitions. This avoids walking the parent chain for every field token.
    scope_alias_definitions: dict[int, dict[str, tuple[str | None, str]]] = defaultdict(dict)
    alias_scope_tables: dict[tuple[int, str], set[str]] = defaultdict(set)
    for alias, definitions in alias_to_tables.items():
        for scope, table_key in definitions:
            alias_scope_tables[(scope, alias)].add(table_key)
    for (scope, alias), candidates in alias_scope_tables.items():
        scope_alias_definitions[scope][alias] = (
            (next(iter(candidates)), "resolved") if len(candidates) == 1 else (None, "ambiguous")
        )
    for scope, alias in derived_aliases:
        scope_alias_definitions[scope].setdefault(alias, (None, "derived"))

    qualifier_requests: dict[int, set[str]] = defaultdict(set)
    for _match, qualifier, _field, scope in qualified_matches:
        qualifier_requests[scope].add(qualifier.casefold())
    scope_children: dict[int, list[int]] = defaultdict(list)
    for scope, parent in scope_parents.items():
        if parent is not None:
            scope_children[parent].append(scope)
    active_aliases: dict[str, list[tuple[str | None, str]]] = defaultdict(list)
    qualifier_resolution: dict[tuple[int, str], tuple[str | None, str]] = {}
    traversal: list[tuple[bool, int, list[str] | None]] = [(True, 0, None)]
    while traversal:
        entering, scope, pushed = traversal.pop()
        if not entering:
            for alias in reversed(pushed or []):
                active_aliases[alias].pop()
            continue
        pushed_aliases: list[str] = []
        for alias, resolution in scope_alias_definitions.get(scope, {}).items():
            active_aliases[alias].append(resolution)
            pushed_aliases.append(alias)
        for alias in qualifier_requests.get(scope, set()):
            qualifier_resolution[(scope, alias)] = (
                active_aliases[alias][-1] if active_aliases.get(alias) else (None, "unknown")
            )
        traversal.append((False, scope, pushed_aliases))
        for child in reversed(scope_children.get(scope, [])):
            traversal.append((True, child, None))

    for match, qualifier, field, field_scope in qualified_matches:
        table_key, resolution = qualifier_resolution.get(
            (field_scope, qualifier.casefold()), (None, "unknown")
        )
        if not table_key:
            unresolved.append({
                "kind": "derived_qualifier" if resolution == "derived" else "ambiguous_qualifier" if resolution == "ambiguous" else "unknown_qualifier",
                "reference": f"{qualifier}.{field}",
                "message": f"限定符 {qualifier} 无法唯一对应到物理表，未推断字段归属",
            })
            continue
        field_key = field.casefold()
        if field_key not in field_seen[table_key]:
            field_seen[table_key].add(field_key)
            table_by_key[table_key]["fields"].append(field)

    # Resolve an unqualified field only when a single physical table makes the
    # ownership provable. For joins, retain the ambiguity instead of guessing.
    # JOIN ... USING(field) is shared by both sides. Never assign it to one
    # physical table merely because a similarly named field was seen elsewhere.
    using_spans: list[tuple[int, int]] = []
    for match in re.finditer(r"\bUSING\s*\(([^)]*)\)", cleaned, re.I):
        using_spans.append(match.span())
        scope = scope_ids[match.start()]
        visible_tables, _derived_visible = scope_visibility.get(scope, (frozenset(), False))
        for field_match in re.finditer(_IDENTIFIER_PART, match.group(1)):
            field = _unquote_identifier(field_match.group(0))
            if len(visible_tables) > 1:
                unresolved.append({
                    "kind": "ambiguous_using_field",
                    "reference": field,
                    "message": f"USING 字段 {field} 同时属于连接两侧，未推断唯一物理表归属",
                })

    aliases = set(alias_to_tables) | {alias for _scope, alias in derived_aliases}
    output_aliases = {
        _alias_key(match.group(1))
        for match in re.finditer(rf'\bAS\s+({_IDENTIFIER_PART})', cleaned, re.I)
    }
    output_aliases.update(
        _alias_key(match.group(1))
        for match in re.finditer(rf'{_IDENTIFIER_PART}\s*\.\s*{_IDENTIFIER_PART}\s+({_IDENTIFIER_PART})(?=\s*(?:,|\bFROM\b))', cleaned, re.I)
        if _alias_key(match.group(1)) not in _SQL_KEYWORDS
    )
    output_aliases.update(scalar_output_aliases)
    output_aliases.update(
        _alias_key(match.group(1))
        for match in re.finditer(rf'\bEND\s+(?:AS\s+)?({_IDENTIFIER_PART})(?=\s*(?:,|\bFROM\b))', cleaned, re.I)
        if _alias_key(match.group(1)) not in _SQL_KEYWORDS
    )
    output_aliases.update(
        _alias_key(match.group(2))
        for match in re.finditer(rf'(?:\bSELECT\b|,)\s*({_IDENTIFIER_PART})\s+({_IDENTIFIER_PART})(?=\s*(?:,|\bFROM\b))', cleaned, re.I)
        if _alias_key(match.group(1)) not in {"all", "distinct"}
        and _alias_key(match.group(2)) not in _SQL_KEYWORDS
    )
    candidates = _unqualified_candidates(
        cleaned,
        aliases | output_aliases,
        ctes,
        [*table_reference_spans, *qualified_field_spans, *using_spans],
    )
    for field, position in candidates:
        field_scope = scope_ids[position]
        visible_tables, derived_visible = scope_visibility.get(field_scope, (frozenset(), False))
        if len(visible_tables) == 1 and not derived_visible:
            table_key = next(iter(visible_tables))
            field_key = field.casefold()
            if field_key not in field_seen[table_key]:
                field_seen[table_key].add(field_key)
                table_by_key[table_key]["fields"].append(field)
        else:
            unresolved.append({
                "kind": "ambiguous_unqualified_field",
                "reference": field,
                "message": f"未限定字段 {field} 无法唯一对应到当前作用域物理表，未推断归属",
            })

    unique_unresolved: list[dict[str, str]] = []
    unresolved_seen: set[tuple[str, str]] = set()
    for item in unresolved:
        key = (item.get("kind", ""), item.get("reference", "") or item.get("message", ""))
        if key in unresolved_seen:
            continue
        unresolved_seen.add(key)
        unique_unresolved.append(item)
    unresolved = unique_unresolved
    if not tables:
        unresolved.append({"kind": "table_not_found", "message": "SQL 中未识别到可证明的物理表"})
    status = "partial" if unresolved else "resolved"
    return {"status": status, "tables": tables, "unresolved": unresolved}


def _split_multi_value(value: Any) -> list[str]:
    return [item.strip() for item in re.split(r"(?:\r?\n)+|[；;、]+", str(value or "")) if item.strip()]


def _config_indicator_pairs(source: dict[str, Any]) -> list[tuple[str, str]]:
    codes = _split_multi_value(source.get("关联画布配置指标代码"))
    names = _split_multi_value(source.get("关联画布配置指标名称"))
    size = max(len(codes), len(names), 1)
    return [
        (codes[index] if index < len(codes) else "", names[index] if index < len(names) else "")
        for index in range(size)
    ]


def build_canvas_dependencies(detail: dict[str, Any]) -> dict[str, Any]:
    source_rows = detail.get("rows") or []
    if len(source_rows) > MAX_DEPENDENCY_CSV_ROWS:
        raise ValueError(f"画布明细行数超过限制（最大 {MAX_DEPENDENCY_CSV_ROWS} 行）")
    rows: list[dict[str, Any]] = []
    aggregate: dict[str, dict[str, dict[str, Any]]] = {layer: {} for layer in LAYERS}
    unresolved_items: list[dict[str, Any]] = []
    parsed_sql_count = 0

    for index, source in enumerate(source_rows):
        row_id = str(index + 1)
        layers: dict[str, Any] = {}
        row_statuses: list[str] = []
        for layer in LAYERS:
            parsed = parse_sql_dependencies(source.get(f"{layer}脚本信息"))
            parsed["source_status"] = str(source.get(f"{layer}状态") or "").strip()
            layers[layer] = parsed
            row_statuses.append(parsed["status"])
            if parsed["status"] != "absent":
                parsed_sql_count += 1
            for table in parsed["tables"]:
                table_key = table["name"].casefold()
                item = aggregate[layer].setdefault(table_key, {
                    "table": table["name"], "fields": [], "indicators": [], "unresolved_count": 0,
                })
                for field in table["fields"]:
                    if field.casefold() not in {value.casefold() for value in item["fields"]}:
                        item["fields"].append(field)
                atomic_code = str(source.get("原子指标代码") or "").strip()
                atomic_name = str(source.get("原子指标名称") or "").strip()
                indicator = {"code": atomic_code, "name": atomic_name}
                if (atomic_code or atomic_name) and indicator not in item["indicators"]:
                    item["indicators"].append(indicator)
                item["unresolved_count"] += len(parsed["unresolved"])
            for unresolved in parsed["unresolved"]:
                unresolved_items.append({
                    "row_id": f"{row_id}-1",
                    "layer": layer,
                    "atomic_indicator_code": str(source.get("原子指标代码") or "").strip(),
                    "atomic_indicator_name": str(source.get("原子指标名称") or "").strip(),
                    **unresolved,
                })
        if all(status == "absent" for status in row_statuses):
            parsing_status = "absent"
        elif any(status in {"partial", "absent"} for status in row_statuses):
            parsing_status = "partial"
        else:
            parsing_status = "resolved"
        associations = _config_indicator_pairs(source)
        for association_index, (config_code, config_name) in enumerate(associations, start=1):
            rows.append({
                "id": f"{row_id}-{association_index}",
                "source_row_id": row_id,
                "config_indicator_code": config_code,
                "config_indicator_name": config_name,
                "atomic_indicator_code": str(source.get("原子指标代码") or "").strip(),
                "atomic_indicator_name": str(source.get("原子指标名称") or "").strip(),
                "indicator_type": str(source.get("指标类型") or "").strip(),
                "parsing_status": parsing_status,
                "layers": layers,
            })

    layer_summary = {layer: sorted(values.values(), key=lambda item: item["table"].casefold()) for layer, values in aggregate.items()}
    config_codes = {
        ("code", row["config_indicator_code"].casefold()) if row["config_indicator_code"]
        else ("name", row["config_indicator_name"].casefold())
        for row in rows
        if row["config_indicator_code"] or row["config_indicator_name"]
    }
    atomic_codes = {row["atomic_indicator_code"] for row in rows if row["atomic_indicator_code"]}
    all_tables = {item["table"].casefold() for values in layer_summary.values() for item in values}
    all_fields = {(item["table"].casefold(), field.casefold()) for values in layer_summary.values() for item in values for field in item["fields"]}
    layer_table_counts = {layer: len(layer_summary.get(layer, [])) for layer in LAYERS}
    return {
        "folder_name": detail.get("folder_name") or "",
        "file_name": detail.get("file_name") or "",
        "summary": {
            "config_indicator_count": len(config_codes),
            "atomic_indicator_count": len(atomic_codes),
            "table_count": len(all_tables),
            "layer_table_counts": layer_table_counts,
            "field_count": len(all_fields),
            "parsed_sql_count": parsed_sql_count,
            "unresolved_count": len(unresolved_items),
        },
        "layers": layer_summary,
        "rows": rows,
        "unresolved_items": unresolved_items,
    }


def filter_dependency_rows(rows: Iterable[dict[str, Any]], *, search: str = "", layer: str = "", status: str = "") -> list[dict[str, Any]]:
    if len(str(search or "")) > MAX_DEPENDENCY_SEARCH_LENGTH:
        raise ValueError(f"搜索条件长度超过限制（最大 {MAX_DEPENDENCY_SEARCH_LENGTH} 字符）")
    tokens = [token.casefold() for token in str(search or "").split() if token]
    normalized_layer = str(layer or "").upper()
    normalized_status = str(status or "").lower()
    filtered: list[dict[str, Any]] = []
    for row in rows:
        selected_layers = [normalized_layer] if normalized_layer in LAYERS else list(LAYERS)
        layer_data = [row.get("layers", {}).get(name, {}) for name in selected_layers]
        effective_status = layer_data[0].get("status", "absent") if normalized_layer in LAYERS else row.get("parsing_status")
        if normalized_status and effective_status != normalized_status:
            continue
        haystack = " ".join([
            str(row.get("config_indicator_code") or ""), str(row.get("config_indicator_name") or ""),
            str(row.get("atomic_indicator_code") or ""), str(row.get("atomic_indicator_name") or ""),
            *[table.get("name", "") for data in layer_data for table in data.get("tables") or []],
            *[field for data in layer_data for table in data.get("tables") or [] for field in table.get("fields") or []],
        ]).casefold()
        if tokens and not all(token in haystack for token in tokens):
            continue
        filtered.append(row)
    return filtered


def _excel_safe_string(value: Any) -> str:
    text = str(value or "")
    return f"'{text}" if text.startswith(("=", "+", "-", "@")) else text


def dependency_rows_to_xlsx(rows: Iterable[dict[str, Any]], folder_name: str, *, status_layer: str = "") -> bytes:
    from openpyxl import Workbook
    from openpyxl.styles import Alignment, Font, PatternFill

    export_rows = list(rows)
    if len(export_rows) > MAX_DEPENDENCY_EXPORT_ROWS:
        raise ValueError(f"导出行数超过限制（最大 {MAX_DEPENDENCY_EXPORT_ROWS} 行），请先缩小筛选范围")
    workbook = Workbook()
    sheet = workbook.active
    sheet.title = "指标依赖字典"
    headers = ["画布配置指标代码", "画布配置指标名称", "原子指标代码", "原子指标名称", "解析状态"]
    for layer in LAYERS:
        headers.extend([f"{layer}表", f"{layer}字段", f"{layer}解析说明"])
    sheet.append([_excel_safe_string(value) for value in headers])
    normalized_status_layer = str(status_layer or "").upper()
    for row in export_rows:
        exported_status = (
            row.get("layers", {}).get(normalized_status_layer, {}).get("status", "absent")
            if normalized_status_layer in LAYERS
            else row.get("parsing_status", "")
        )
        values = [
            row.get("config_indicator_code", ""), row.get("config_indicator_name", ""),
            row.get("atomic_indicator_code", ""), row.get("atomic_indicator_name", ""), exported_status,
        ]
        for layer in LAYERS:
            data = row.get("layers", {}).get(layer, {})
            values.extend([
                "\n".join(table.get("name", "") for table in data.get("tables") or []),
                "\n".join(f'{table.get("name", "")}: {", ".join(table.get("fields") or [])}' for table in data.get("tables") or []),
                "\n".join(item.get("message", "") for item in data.get("unresolved") or []),
            ])
        sheet.append([_excel_safe_string(value) for value in values])
    fill = PatternFill("solid", fgColor="E8EEF9")
    for cell in sheet[1]:
        cell.data_type = "s"
        cell.font = Font(bold=True)
        cell.fill = fill
        cell.alignment = Alignment(horizontal="center", vertical="center")
    sheet.freeze_panes = "A2"
    sheet.auto_filter.ref = sheet.dimensions
    for column in sheet.columns:
        letter = column[0].column_letter
        max_length = max(len(str(cell.value or "")) for cell in column)
        sheet.column_dimensions[letter].width = min(max(max_length + 2, 14), 48)
        for cell in column[1:]:
            if isinstance(cell.value, str):
                cell.data_type = "s"
            cell.alignment = Alignment(vertical="top", wrap_text=True)
    sheet["A1"].comment = None
    workbook.properties.title = f"{folder_name} 指标依赖字典"
    output = BytesIO()
    workbook.save(output)
    return output.getvalue()
