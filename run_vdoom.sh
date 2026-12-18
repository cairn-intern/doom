#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

echo "Compiling vdoom..."
v -enable-globals -o vdoom .

WAD="${1:-$ROOT/wads/doom1.wad}"
shift || true

exec "$ROOT/vdoom" "$WAD" --window --loop "$@"
