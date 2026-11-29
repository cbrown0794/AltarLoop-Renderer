# Altar Loops · PoC Renderer

Authorized local proof-of-concept evaluation renderer built from client-side Altar Loops Studio assets.

## Quick Start

Launch the desktop GUI (opens Chrome app window with OpenGL ANGLE GPU acceleration):

```powershell
python gui_server.py
```

Or run headless CLI exports directly:

```powershell
python render_app.py al1_clean.txt --out outputs/render.mp4 --width 1920 --height 1080 --fps 30
```

## Capabilities

- **Inputs:** Full `AL1-` codes, `AL-` short codes / `altarloops.com/s/<id>` links, Studio `?d=` and `#hash` URLs (including `seed=` and legacy `TEST_LOOKS` remapping), and JSON configs.
- **Shaders & Finishes:** All `321` looks (including paintings `249–254` and raytraced scenes `287–320`), all `218` finishes (`Clean` 8-tap temporal AA + `8-position` edge AA + `PR_L` fallback), `fcol`/`sg*` gradient maps, `oc*` HSV tuning, keyframes (`kf`), slider motion (`mo_*`), and dynamics (`dy*`/`df*`).
- **Text & Fonts:** All `48` animated `AltarTextFX` treatments (`fx`), `word`, `scroll`, `ticker`, `crt` modes, all `9` bundled Studio font families (`+ IBM Plex Mono`), Windows system/custom `f:Family|weight|i` keys, and user-uploaded `.ttf`/`.otf`/`.woff`/`.woff2` files via `+ Add Font` (or `--font`).
- **Media & Codecs:** Optional Look `204` image/video media (`--media`) and overlay images (`--overlay`), exporting to H.264 (`.mp4`), ProRes 4444 (`.mov`), or HAP (`.mov`) at `720p`, `1080p`, `4K`, portrait (`1080×1920`), square (`1080×1080`), or custom sizes.

## Files

- `gui_server.py` / `gui.html` — Local HTTP server and desktop GUI (preview, scrub, assets, export progress/cancel)
- `render_app.py` — Headless CLI & CDP/GL export pipeline
- `poc_renderer.html` — WebGL + Text FX / DOM stage runtime (`?preview=1` and export modes)
- `extract_bundle.js` / `poc_bundle.json` — Extracts GLSL shaders, look/finish defaults, palettes, and text configs from `studio.js`
- `studio_src/` — Bundled fonts, painting textures (`249–254`), `text-fx.js`, `scripture.js`

## macOS Porting Notes

This codebase uses only the Python 3 standard library (`http.server`, `subprocess`, `socket`, `json`, etc.) plus Google Chrome and `ffmpeg` — no `pip install` packages are required. To port from Windows to macOS, only a few OS-specific spots need updating:

1. **Binary paths ([render_app.py](render_app.py), [gui_server.py](gui_server.py)):**
   - Replace hardcoded `FFMPEG` (`C:\Users\...\ffmpeg.exe`) with `shutil.which("ffmpeg")` (e.g. via `brew install ffmpeg`).
   - Replace hardcoded `CHROME` (`C:\Program Files\Google\Chrome\Application\chrome.exe`) with `/Applications/Google Chrome.app/Contents/MacOS/Google Chrome` (or `shutil.which("google-chrome")` / Chromium).
2. **Open Outputs folder ([gui_server.py](gui_server.py)):**
   - Replace `subprocess.Popen(["explorer.exe", str(OUT_DIR)])` in `/api/open-outputs` with `subprocess.Popen(["open", str(OUT_DIR)])`.
3. **WebGL / ANGLE flags ([render_app.py](render_app.py), [gui_server.py](gui_server.py)):**
   - Windows uses `--use-gl=angle --use-angle=gl` to bypass Direct3D/FXC shader compiler hangs; on macOS, remove OpenGL override or use `--use-angle=metal` / Chrome's default Metal WebGL backend.
4. **Video codecs:**
   - Ensure the installed `ffmpeg` supports `libx264` (H.264 `.mp4`), `prores_ks` (ProRes 4444 `.mov`), and `hap` (HAP `.mov`), which standard Homebrew `ffmpeg` includes.
