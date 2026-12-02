#!/usr/bin/env bash
# Sync freestanding C engine artifacts (wasmz.c, wasmz.h, zig.h) and host libwasmz.a
# from sibling/configured wasmz repo into third_party/wasmz/.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WASMZ_DIR="${WASMZ_DIR:-$(cd "$ROOT/.." && pwd)/wasmz}"
DEST="$ROOT/third_party/wasmz"

if [[ "${WASMZ_SKIP_SYNC:-0}" == "1" ]] && [[ -f "$DEST/src/wasmz.c" ]] && [[ -f "$DEST/lib/libwasmz.a" ]]; then
    exit 0
fi

if [[ ! -d "$WASMZ_DIR" || ! -f "$WASMZ_DIR/build.zig" ]]; then
    if [[ -f "$DEST/src/wasmz.c" && -f "$DEST/include/wasmz.h" && -f "$DEST/include/zig.h" && -f "$DEST/lib/libwasmz.a" ]]; then
        echo "[sync-wasmz] Using prebuilt engine artifacts in $DEST"
        exit 0
    fi
    echo "wasmz repo not found at $WASMZ_DIR and $DEST is incomplete. Set WASMZ_DIR=/path/to/wasmz." >&2
    exit 1
fi

echo "[sync-wasmz] Building engine artifacts from $WASMZ_DIR..."
(
    cd "$WASMZ_DIR"
    if zig build --help 2>&1 | grep -q "embed-c"; then
        mise exec -- zig build embed-c
    else
        mise exec -- zig build esp32s3
    fi
    mise exec -- zig build -Doptimize=ReleaseFast
)

mkdir -p "$DEST/src" "$DEST/include" "$DEST/lib"
if [[ -f "$WASMZ_DIR/zig-out/embed/src/wasmz.c" ]]; then
    cp "$WASMZ_DIR/zig-out/embed/src/wasmz.c" "$DEST/src/wasmz.c"
    cp "$WASMZ_DIR/zig-out/embed/include/wasmz.h" "$DEST/include/wasmz.h"
    cp "$WASMZ_DIR/zig-out/embed/include/zig.h" "$DEST/include/zig.h"
else
    cp "$WASMZ_DIR/zig-out/esp32s3/src/wasmz.c" "$DEST/src/wasmz.c"
    cp "$WASMZ_DIR/zig-out/esp32s3/include/wasmz.h" "$DEST/include/wasmz.h"
    cp "$WASMZ_DIR/zig-out/esp32s3/include/zig.h" "$DEST/include/zig.h"
fi
cp "$WASMZ_DIR/zig-out/lib/libwasmz.a" "$DEST/lib/libwasmz.a"
echo "[sync-wasmz] Synced engine artifacts -> $DEST"
