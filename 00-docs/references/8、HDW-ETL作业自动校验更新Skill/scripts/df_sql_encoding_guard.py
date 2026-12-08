"""Shared DataFactory SQL encoding guard."""

from __future__ import annotations


MOJIBAKE_PATTERNS = [
    "鎶藉",
    "鑴氭",
    "涓撲",
    "娴嬭",
    "鏀惧",
    "鐩",
    "鏁版",
    "闅忚",
    "瑙勫",
    "澧為",
    "绮掑",
    "杩戣",
    "鍏ラ",
    "鍑洪",
    "鎮ｈ",
    "鏈",
    "鍖婚",
    "缂栧",
    "濮撳",
    "閫昏",
    "鈫",
]


class ScriptEncodingError(RuntimeError):
    pass


def validate_sql_text_not_garbled(sql_text: str, *, context: str = "SQL script") -> None:
    if "\ufffd" in sql_text:
        raise ScriptEncodingError(f"{context}: replacement character found; SQL text may be encoding-corrupted")

    if "????" in sql_text:
        raise ScriptEncodingError(f"{context}: repeated question marks found; SQL text may contain garbled Chinese")

    matched = [pattern for pattern in MOJIBAKE_PATTERNS if pattern in sql_text]
    if matched:
        raise ScriptEncodingError(
            f"{context}: garbled Chinese pattern found: {', '.join(matched[:5])}"
        )
