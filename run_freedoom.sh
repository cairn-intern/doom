#!/usr/bin/env bash
# Build and play Freedoom Phase 2, or Phase 1 with ./run_freedoom.sh 1.
# Extra options go to vdoom, e.g. ./run_freedoom.sh 1 --warp 1 3
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PHASE=2
if [[ "${1:-}" == 1 || "${1:-}" == 2 ]]; then
	PHASE="$1"
	shift
fi
exec "$ROOT/run_vdoom.sh" "$ROOT/wads/freedoom${PHASE}.wad" "$@"
