#!/usr/bin/env bash
# Create a Python 3.12 environment with PERD's worker SDK and its page toolkit.
# Usage: setup_env.sh VENV_DIR
set -euo pipefail
venv="${1:?usage: setup_env.sh VENV_DIR}"
sdk="perd-worker[page]==0.9.0"
if command -v uv >/dev/null 2>&1; then
  uv venv -q --python 3.12 "$venv"
  uv pip install -q --python "$venv/bin/python" --index-strategy unsafe-best-match \
    --extra-index-url https://download.pytorch.org/whl/cpu "$sdk" pytest
else
  python3 -m venv "$venv"
  "$venv/bin/pip" install -q --upgrade pip
  "$venv/bin/pip" install -q "$sdk" pytest
fi
"$venv/bin/python" -c "import perd_worker, perdlit; print('perd-worker ready')"
