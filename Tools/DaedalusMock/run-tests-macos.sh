#!/bin/sh
set -eu

project_dir=$(CDPATH= cd "$(dirname "$0")" && pwd)
venv="$project_dir/.macos.venv"
python="$venv/bin/python"

if ! "$python" -c 'import sys; sys.exit(sys.version_info < (3, 12))' 2>/dev/null; then
    if ! python3 -c 'import sys; sys.exit(sys.version_info < (3, 12))' 2>/dev/null; then
        echo 'DaedalusMock requires Python 3.12 or newer. Make sure python3 in the VS Code terminal points to it.' >&2
        exit 1
    fi
    python3 -m venv "$venv"
fi

if ! "$python" -c 'import daedalus_mock, pytest' >/dev/null 2>&1; then
    "$python" -m pip install -e "$project_dir[dev]"
fi

exec "$python" -m pytest "$@"
