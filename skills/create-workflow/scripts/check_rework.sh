#!/usr/bin/env bash
# Check a rework the way PERD's build does, in a local environment:
# required files, perd.toml, requirements, the page's dry render and the tests.
# Usage: check_rework.sh REPO_DIR VENV_DIR
set -euo pipefail
repo="$(cd "${1:?usage: check_rework.sh REPO_DIR VENV_DIR}" && pwd)"
venv="$(cd "${2:?usage: check_rework.sh REPO_DIR VENV_DIR}" && pwd)"
py="$venv/bin/python"

missing=()
for f in workflow.py page.py perd.toml requirements.txt README.md CHANGELOG.md tests/conftest.py tests/test_perd_checks.py; do
  [[ -f "$repo/$f" ]] || missing+=("$f")
done
if ((${#missing[@]})); then
  echo "missing: ${missing[*]}" >&2
  exit 1
fi
if grep -qiE '^\s*perd[-_]worker' "$repo/requirements.txt"; then
  echo "requirements.txt must leave perd-worker to the build" >&2
  exit 1
fi
if find "$repo" -path "$repo/.git" -prune -o -type l -print | grep -q .; then
  echo "the rework must not contain symbolic links" >&2
  exit 1
fi

if command -v uv >/dev/null 2>&1; then
  uv pip install -q --python "$py" --index-strategy unsafe-best-match -r "$repo/requirements.txt"
else
  "$py" -m pip install -q -r "$repo/requirements.txt"
fi
# The SDK is installed last, as PERD's build does, so its pins win.
if command -v uv >/dev/null 2>&1; then
  uv pip install -q --python "$py" "perd-worker[page]==0.9.0" pytest
else
  "$py" -m pip install -q "perd-worker[page]==0.9.0" pytest
fi

cd "$repo"
"$py" -c 'from perdlit._script import check_page; print("page:", check_page("page", "workflow"))'
"$py" -m pytest -q tests
