#!/usr/bin/env bash
# Build and play Freedoom Phase 1. Extra options go to vdoom, e.g. ./run_freedoom1.sh --warp 1 3
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

echo "Compiling vdoom..."
v -enable-globals -o vdoom .

exec "$ROOT/vdoom" "$ROOT/wads/freedoom1.wad" --window --loop "$@"
