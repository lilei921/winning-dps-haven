#!/usr/bin/env python3
from __future__ import annotations

import json
from pathlib import Path
from typing import Any

from openpyxl import load_workbook


ROOT = Path(__file__).resolve().parents[1]
OUTPUTS_DIR = ROOT / "outputs"
OUT_JSON = ROOT / "tmp" / "outputs_hdw_etl_excels_merge_data.json"


def cell_value(value: Any) -> Any:
    if value is None:
        return ""
    if isinstance(value, (str, int, float, bool)):
        return value
    return str(value)


def read_workbook(path: Path) -> dict[str, Any]:
    wb = load_workbook(path, read_only=False, data_only=True)
    ws = wb.worksheets[0]
    headers = [cell_value(ws.cell(1, col).value) for col in range(1, ws.max_column + 1)]
    rows: list[list[Any]] = []
    for row in ws.iter_rows(min_row=2, max_col=ws.max_column, values_only=True):
        values = [cell_value(value) for value in row]
        if any(value != "" for value in values):
            rows.append(values)
    return {
        "file_name": path.name,
        "sheet_name": ws.title,
        "headers": headers,
        "rows": rows,
        "row_count": len(rows),
        "column_count": len(headers),
    }


def main() -> None:
    files = sorted(
        [
            path
            for path in OUTPUTS_DIR.glob("*.xlsx")
            if "HDW-ETL" in path.name and not path.name.startswith("~$")
        ],
        key=lambda path: path.name,
    )
    workbooks = [read_workbook(path) for path in files]
    canonical_headers = workbooks[0]["headers"] if workbooks else []
    header_mismatches = [
        {
            "file_name": item["file_name"],
            "headers": item["headers"],
        }
        for item in workbooks
        if item["headers"] != canonical_headers
    ]
    payload = {
        "source_dir": str(OUTPUTS_DIR),
        "file_count": len(workbooks),
        "canonical_headers": canonical_headers,
        "header_mismatches": header_mismatches,
        "workbooks": workbooks,
        "total_rows": sum(item["row_count"] for item in workbooks),
    }
    OUT_JSON.parent.mkdir(parents=True, exist_ok=True)
    OUT_JSON.write_text(json.dumps(payload, ensure_ascii=False, indent=2), encoding="utf-8")
    print(
        json.dumps(
            {
                "output": str(OUT_JSON),
                "file_count": payload["file_count"],
                "total_rows": payload["total_rows"],
                "header_mismatches": len(header_mismatches),
            },
            ensure_ascii=False,
            indent=2,
        )
    )


if __name__ == "__main__":
    main()
