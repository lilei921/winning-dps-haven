#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT_DIR"

if [[ -x "$ROOT_DIR/.venv/bin/python" ]]; then
  PYTHON_BIN="$ROOT_DIR/.venv/bin/python"
else
  PYTHON_BIN="python3"
fi

PYTHONPATH="$ROOT_DIR" "$PYTHON_BIN" -m app.server \
  --host 127.0.0.1 \
  --port "${PORT:-8765}" \
  --config "$ROOT_DIR/config/datasource.json" \
  --script-source-config "$ROOT_DIR/config/script_source.json" \
  --environment-config "$ROOT_DIR/config/environments.json" \
  --output "$ROOT_DIR/output"
