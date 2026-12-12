#!/usr/bin/env bash
#
# build-wasm-docker.sh — build OpenClaw for the web (WebAssembly / Emscripten)
# using Docker, so no Emscripten toolchain is needed on the host.
#
# Prerequisites:
#   - Docker installed and running
#   - Your own legally-obtained CLAW.REZ placed in Build_Release/
#   - ASSETS.ZIP present in Build_Release/. Regenerate it with:
#       (cd Build_Release/ASSETS && zip -r ../ASSETS.ZIP .)
#
# Usage: run this script from the repository root:
#       ./build-wasm-docker.sh

set -euo pipefail

if [ ! -f "Build_Release/CLAW.REZ" ]; then
    echo "ERROR: Build_Release/CLAW.REZ not found." >&2
    echo "Place your own legally-obtained CLAW.REZ into Build_Release/ first." >&2
    exit 1
fi

if [ ! -f "Build_Release/ASSETS.ZIP" ]; then
    echo "ERROR: Build_Release/ASSETS.ZIP not found." >&2
    echo "Regenerate it with: (cd Build_Release/ASSETS && zip -r ../ASSETS.ZIP .)" >&2
    exit 1
fi

# Extern_Config=OFF embeds Build_Release/config.xml in the data package.
# Without it the game has to synthesize a default config at startup, and the
# generated default is incomplete (see OpenClaw/Engine/GameApp/BaseGameApp.cpp).
docker run --rm \
    -v "$PWD":/src \
    -w /src \
    emscripten/emsdk:latest \
    bash -c 'mkdir -p build-wasm && cd build-wasm && emcmake cmake -DEmscripten=1 -DExtern_Config=OFF .. && make -j$(nproc)'

echo ""
echo "Build complete. Web outputs are in:"
echo "  Build_Release/openclaw.html"
echo "  Build_Release/openclaw.js"
echo "  Build_Release/openclaw.wasm"
echo "  Build_Release/openclaw.data"
echo ""
echo "Serve the Build_Release/ directory with any static file server,"
echo "e.g.: python3 -m http.server --directory Build_Release 8080"
echo "then open http://localhost:8080/openclaw.html"
