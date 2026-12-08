import argparse
import json
import zipfile
from pathlib import Path


SKIP_DIRS = {
    ".git",
    ".tmp_pg8000",
    "node_modules",
    "__pycache__",
    ".venv",
    "venv",
}

ZIP_EXTS = {".zip", ".xlsx", ".xlsm", ".docx", ".pptx"}


def iter_files(root: Path):
    for path in root.rglob("*"):
        if any(part in SKIP_DIRS for part in path.parts):
            continue
        if path.is_file():
            yield path


def bytes_contains(data: bytes, target: str):
    lower = target.lower().encode("utf-8")
    upper = target.upper().encode("utf-8")
    utf16_lower = target.lower().encode("utf-16le")
    utf16_upper = target.upper().encode("utf-16le")
    data_lower = data.lower()
    return lower in data_lower or upper in data or utf16_lower in data_lower or utf16_upper in data


def scan_regular(path: Path, target: str):
    try:
        with path.open("rb") as f:
            data = f.read()
    except OSError as exc:
        return [], str(exc)
    return ([{"entry": None}] if bytes_contains(data, target) else []), None


def scan_zip(path: Path, target: str):
    hits = []
    try:
        with zipfile.ZipFile(path) as zf:
            for info in zf.infolist():
                if info.is_dir():
                    continue
                try:
                    data = zf.read(info)
                except Exception:
                    continue
                if bytes_contains(data, target):
                    hits.append({"entry": info.filename})
    except zipfile.BadZipFile:
        return scan_regular(path, target)
    except OSError as exc:
        return [], str(exc)
    return hits, None


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--root", required=True)
    parser.add_argument("--table", required=True)
    args = parser.parse_args()

    root = Path(args.root)
    target = args.table
    hits = []
    errors = []
    scanned = 0
    for path in iter_files(root):
        scanned += 1
        if path.suffix.lower() in ZIP_EXTS:
            file_hits, error = scan_zip(path, target)
        else:
            file_hits, error = scan_regular(path, target)
        if error:
            errors.append({"file": str(path), "error": error})
            continue
        for hit in file_hits:
            hits.append({"file": str(path), "entry": hit["entry"]})

    print(json.dumps(
        {
            "root": str(root),
            "table": target,
            "scanned_files": scanned,
            "hit_count": len(hits),
            "hits": hits,
            "error_count": len(errors),
            "errors": errors[:20],
        },
        ensure_ascii=False,
        indent=2,
    ))


if __name__ == "__main__":
    main()
