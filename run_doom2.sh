#!/usr/bin/env bash
# Build and play Doom II. Extra options go to vdoom, e.g. ./run_doom2.sh --warp 6
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec "$ROOT/run_vdoom.sh" "$ROOT/wads/doom2.wad" "$@"
