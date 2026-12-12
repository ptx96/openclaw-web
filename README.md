# OpenClaw Web (Captain Claw 1997 reimplementation, web build)

A C++ reimplementation of **Captain Claw** (1997), the classic platformer by Monolith
Productions, built with SDL2 and Box2D — ported to run in the browser via
WebAssembly (Emscripten).

Upstream project: <https://github.com/pjasicek/OpenClaw>

## Play online

<https://ptx96.github.io/openclaw-web/>

The web build is published from the `gh-pages` branch of this repository.

## License

GPL-3.0, same as upstream.

> **Legal note:** this repository contains **no game assets**. Captain Claw is a
> copyrighted commercial game. You must provide your own legally-obtained
> `CLAW.REZ` file from the original game before building or playing.

## Requirements

- **For the WASM build:** Docker (recommended, zero host dependencies) *or* a local
  [emsdk](https://emscripten.org/) installation; plus `cmake` and `make`.
- **For a native build (Linux):** SDL2 development libraries:
  `libsdl2-dev libsdl2-image-dev libsdl2-mixer-dev libsdl2-ttf-dev libsdl2-gfx-dev`,
  plus `timidity` and `freepats` for MIDI music.

## Getting the game data

1. Put your own `CLAW.REZ` into `Build_Release/`.
2. Make sure `ASSETS.ZIP` exists in `Build_Release/`; regenerate it from the
   included asset directory with:

   ```sh
   (cd Build_Release/ASSETS && zip -r ../ASSETS.ZIP .)
   ```

## Building natively (Linux)

```sh
sudo apt install libsdl2-dev libsdl2-image-dev libsdl2-mixer-dev \
    libsdl2-ttf-dev libsdl2-gfx-dev timidity freepats

mkdir -p build && cd build
cmake ..
make -j$(nproc)
```

The executable is written to `Build_Release/openclaw`.

## Building for the web (WASM)

### Option A: Docker (recommended, zero host dependencies)

```sh
./build-wasm-docker.sh
```

This runs the official `emscripten/emsdk:latest` image against the repo and
produces the four output files listed below.

### Option B: local emsdk

```sh
git clone https://github.com/emscripten-core/emsdk.git
cd emsdk && ./emsdk install latest && ./emsdk activate latest
source ./emsdk_env.sh

cd <repo-root>
mkdir -p build-wasm && cd build-wasm
emcmake cmake -DEmscripten=1 ..
make -j$(nproc)
```

### Output files

| File | Purpose |
|------|---------|
| `Build_Release/openclaw.html` | Entry page (patched to call `_claw_main`) |
| `Build_Release/openclaw.js`   | Emscripten loader |
| `Build_Release/openclaw.wasm` | The compiled game |
| `Build_Release/openclaw.data` | Preloaded game data (CLAW.REZ, ASSETS.ZIP, fonts, ...) |

## Running in a browser

Serve `Build_Release/` with any static file server and open `openclaw.html`:

```sh
python3 -m http.server --directory Build_Release 8080
# then open http://localhost:8080/openclaw.html
```

Deployment to GitHub Pages (or any other static hosting) works out of the box —
the game is entirely static files.

### Deploying on GitHub Pages (>100 MB data file)

GitHub rejects any single file larger than 100 MB, and `openclaw.data` is ~120 MB.
For the published build the data package is therefore shipped **gzip-compressed**
as `openclaw.data.gz` (~64 MB):

```sh
gzip -9 -c Build_Release/openclaw.data > openclaw.data.gz
```

`Build_Release/openclaw.html` contains a small loader shim that downloads
`openclaw.data.gz`, decompresses it in the browser with
`DecompressionStream('gzip')`, and hands the resulting Blob URL to Emscripten
through `Module.locateFile`. The generated `openclaw.js`/`openclaw.wasm` are
used unmodified.

The `gh-pages` branch of this repository holds exactly that: `openclaw.html`,
`openclaw.js`, `openclaw.wasm`, `openclaw.data.gz`, plus an `index.html` redirect.
If you rebuild, update the uncompressed size in the `var total = ...` line of
`Build_Release/openclaw.html` so the progress indicator stays accurate.

## Web-specific fixes

Three changes are required for the browser build and are already applied here:

| File | Fix |
|------|-----|
| `OpenClaw/Engine/GameApp/MainLoop.cpp` | No `$HOME`/`getpwuid()` in the browser: use the virtual path `/home/user/.config/openclaw/` under `__EMSCRIPTEN__`. |
| `OpenClaw/Engine/GameApp/BaseGameApp.cpp` | `CreateDefaultAssetsConfig()` now emits the mandatory `<CustomArchive>` element. |
| `CMakeLists.txt` / build script | Build with `-DExtern_Config=OFF` so `config.xml` is embedded in the data package instead of relying on the synthesized default. |

## Known limitations on the web

- **No sound effects and no MIDI music.** The Emscripten SDL_mixer port does not
  support the audio backends used here; the game detects this and continues
  silently.
- Fade-in/fade-out effects may be imperfect.
- Firefox ALT-key quirk: if key handling misbehaves, use fullscreen mode.

## Project layout

| Directory | Contents |
|-----------|----------|
| `OpenClaw/` | Game engine and application source code |
| `Box2D/` | Box2D physics library (vendored) |
| `libwap/` | Small helper library used by the engine |
| `ThirdParty/Tinyxml/` | TinyXML XML parser (vendored) |
| `MidiProc/` | MIDI processing (Windows-only in CMake, kept for completeness) |
| `Build_Release/` | Build outputs and bundled non-game assets (fonts, config, UI assets) |
