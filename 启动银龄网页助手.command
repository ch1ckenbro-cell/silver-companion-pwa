#!/bin/zsh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

python3 -m http.server 4173 >/tmp/silver-companion-pwa.log 2>&1 &
SERVER_PID=$!
sleep 1
open "http://127.0.0.1:4173/SilverCompanionPWA/"
echo "$SERVER_PID" > /tmp/silver-companion-pwa.pid
