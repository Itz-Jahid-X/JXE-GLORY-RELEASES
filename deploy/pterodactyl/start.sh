#!/usr/bin/env bash
set -euo pipefail

export JXE_DATA_DIR="${JXE_DATA_DIR:-/home/container/data}"
mkdir -p "$JXE_DATA_DIR"

if [ -x /home/container/JXEGLORY ]; then
    exec /home/container/JXEGLORY --port "${SERVER_PORT:-${PORT:-20000}}" --data-dir "$JXE_DATA_DIR"
fi

if command -v JXEGLORY >/dev/null 2>&1; then
    exec JXEGLORY --port "${SERVER_PORT:-${PORT:-20000}}" --data-dir "$JXE_DATA_DIR"
fi

curl -fsSL "https://raw.githubusercontent.com/Itz-Jahid-X/JXE-GLORY-RELEASES/main/install.sh" | JXE_INSTALL_DIR="/home/container" JXE_BIN_DIR="/home/container" JXE_NO_AUTOSTART=1 bash
exec /home/container/JXEGLORY --port "${SERVER_PORT:-${PORT:-20000}}" --data-dir "$JXE_DATA_DIR"
