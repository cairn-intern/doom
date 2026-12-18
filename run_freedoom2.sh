#!/usr/bin/env bash
# Build and play Freedoom Phase 2. Extra options go to vdoom, e.g. ./run_freedoom2.sh --warp 6
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

echo "Compiling vdoom..."
v -enable-globals -o vdoom .

exec "$ROOT/vdoom" "$ROOT/wads/freedoom2.wad" --window --loop "$@"
