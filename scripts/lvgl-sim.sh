#!/usr/bin/env bash
# Build libwasmz + LVGL guest .wasm + macOS SDL2 simulator and run the Wasm UI.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SIM_BUILD="$ROOT/sim/build"

cd "$ROOT"
if [[ ! -f "$ROOT/third_party/wasmz/lib/libwasmz.a" ]]; then
    "$ROOT/scripts/sync-wasmz.sh"
fi
mise exec -- zig build

cmake -S "$ROOT/sim" -B "$SIM_BUILD" -DCMAKE_BUILD_TYPE=Release >/dev/null
cmake --build "$SIM_BUILD" -j"$(sysctl -n hw.ncpu)"

WASM_APP="${1:-$ROOT/zig-out/esp32s3/lvgl_demo.wasm}"
shift || true
exec "$SIM_BUILD/wasmz-lvgl-sim" "$WASM_APP" "$@"
