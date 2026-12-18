#!/usr/bin/env bash
# Build and play Doom II. Extra options go to vdoom, e.g. ./run_doom2.sh --warp 6
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

echo "Compiling vdoom..."
v -enable-globals -o vdoom .

exec "$ROOT/vdoom" "$ROOT/wads/doom2.wad" --window --loop "$@"
