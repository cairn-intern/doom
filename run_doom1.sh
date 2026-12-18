#!/usr/bin/env bash
# Build and play Doom 1 shareware. Extra options go to vdoom, e.g. ./run_doom1.sh --warp 1 3
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

echo "Compiling vdoom..."
v -enable-globals -o vdoom .

exec "$ROOT/vdoom" "$ROOT/wads/doom1.wad" --window --loop "$@"
