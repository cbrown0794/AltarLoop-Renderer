import argparse
import base64
import hashlib
import http.server
import json
import os
import pathlib
import re
import socket
import struct
import subprocess
import sys
import threading
import time
import urllib.parse
import urllib.request

ROOT = pathlib.Path(__file__).resolve().parent
FFMPEG = r"C:\Users\Connor\AppData\Local\Overwolf\Extensions\ncfplpkmiejjaklknfnkgcpapnhkggmlcppckhcb\270.0.25\obs\bin\64bit\ffmpeg.exe"
CHROME = r"C:\Program Files\Google\Chrome\Application\chrome.exe"

MIME = {
    ".html": "text/html; charset=utf-8",
    ".js": "application/javascript; charset=utf-8",
    ".css": "text/css; charset=utf-8",
    ".json": "application/json; charset=utf-8",
    ".txt": "text/plain; charset=utf-8",
    ".woff": "font/woff",
    ".woff2": "font/woff2",
    ".ttf": "font/ttf",
    ".otf": "font/otf",
    ".svg": "image/svg+xml",
    ".jpg": "image/jpeg",
    ".jpeg": "image/jpeg",
    ".png": "image/png",
    ".webp": "image/webp",
    ".mp4": "video/mp4",
    ".mov": "video/quicktime",
    ".webm": "video/webm",
}


def parse_font_meta(data: bytes, filename: str) -> tuple[str, int, str]:
    """Extract (family, weight, style) from TTF/OTF sfnt tables, matching scripture.js fontInfo."""
    fam = ""
    weight = 400
    italic = False
    try:
        if len(data) >= 12:
            tag = struct.unpack(">I", data[:4])[0]
            if tag not in (0x774F4646, 0x774F4632):  # not woff/woff2
                num_tables = struct.unpack(">H", data[4:6])[0]
                tables = {}
                for i in range(num_tables):
                    o = 12 + i * 16
                    if o + 16 <= len(data):
                        tname = data[o:o + 4].decode("latin1", errors="ignore")
                        tables[tname] = struct.unpack(">I", data[o + 8:o + 12])[0]
                if "OS/2" in tables and tables["OS/2"] + 64 <= len(data):
                    os2 = tables["OS/2"]
                    weight = struct.unpack(">H", data[os2 + 4:os2 + 6])[0] or 400
                    italic = bool(struct.unpack(">H", data[os2 + 62:os2 + 64])[0] & 1)
                if "name" in tables:
                    nt = tables["name"]
                    cnt = struct.unpack(">H", data[nt + 2:nt + 4])[0]
                    so = nt + struct.unpack(">H", data[nt + 4:nt + 6])[0]
                    got = {}
                    for j in range(cnt):
                        r = nt + 6 + j * 12
                        if r + 12 > len(data):
                            break
                        pid, _, _, nid, ln, off = struct.unpack(">HHHHHH", data[r:r + 12])
                        if nid not in (1, 2, 16, 17) or nid in got:
                            continue
                        raw = data[so + off:so + off + ln]
                        s_val = raw.decode("utf-16-be", errors="ignore") if pid in (0, 3) else raw.decode("latin1", errors="ignore")
                        if s_val:
                            got[nid] = s_val
                    fam = got.get(16) or got.get(1) or ""
    except Exception:
        fam = ""
    if not fam:
        stem = re.sub(r"\.[^.]+$", "", pathlib.Path(filename).name)
        fam = re.sub(r"[-_]+", " ", stem).strip() or "CustomFont"
        if re.search(r"\bbold\b", fam, re.I):
            weight = 700
        if re.search(r"\bitalic\b", fam, re.I):
            italic = True
    weight = max(100, min(900, round(weight / 100) * 100 or 400))
    fam = fam.replace('"', "").replace("|", "").strip()
    return fam, weight, ("italic" if italic else "normal")


def build_custom_fonts_css(custom_dir: pathlib.Path, extra_paths=None) -> tuple[str, list]:
    """Generate @font-face CSS and font metadata list for custom font files."""
    files = []
    if custom_dir.exists():
        for ext in ("*.ttf", "*.otf", "*.woff", "*.woff2"):
            files.extend(sorted(custom_dir.glob(ext)))
    extra_map = {}
    for ep in (extra_paths or []):
        p = pathlib.Path(ep)
        if p.is_file():
            key = f"/extra_font/{p.name}"
            extra_map[key] = p
            files.append((key, p))

    css_rules = []
    meta = []
    fmt_map = {".woff2": "woff2", ".woff": "woff", ".ttf": "truetype", ".otf": "opentype"}
    for item in files:
        if isinstance(item, tuple):
            url_path, fp = item
        else:
            fp = item
            url_path = "/custom_fonts/" + urllib.parse.quote(fp.name)
        fam, w, st = parse_font_meta(fp.read_bytes(), fp.name)
        fmt = fmt_map.get(fp.suffix.lower(), "truetype")
        css_rules.append(
            f"@font-face{{font-family:'{fam}';font-weight:{w};font-style:{st};font-display:swap;"
            f"src:url({url_path}) format('{fmt}');}}"
        )
        key = f"f:{fam}" + (f"|{w}" if (w != 400 or st == "italic") else "") + ("|i" if st == "italic" else "")
        meta.append({"key": key, "family": fam, "weight": w, "style": st, "file": fp.name})
    return "\n".join(css_rules), meta


def decode_input_to_design(raw_input: str, bundle: dict) -> dict:
    raw = str(raw_input or "").strip()
    if not raw:
        raise ValueError("Empty input.")

    # Check if input is a local file path (guard against long base64/URL strings on Windows)
    if len(raw) < 260 and "\n" not in raw and "\r" not in raw:
        try:
            p = pathlib.Path(raw)
            if p.is_file():
                raw = p.read_text(encoding="utf-8").strip()
        except OSError:
            pass

    test_looks = bundle.get("TEST_LOOKS") or {}

    def apply_test_looks(d_obj: dict) -> dict:
        s_map = d_obj.get("s")
        if isinstance(s_map, dict) and "look" in s_map:
            try:
                lk_key = str(int(round(float(s_map["look"]))))
                if lk_key in test_looks:
                    s_map["look"] = test_looks[lk_key]
            except (TypeError, ValueError):
                pass
        return d_obj

    # JSON object directly (either {v,seed,s,...} or bare settings dict)
    if raw.startswith("{"):
        obj = json.loads(raw)
        if isinstance(obj, dict) and "s" not in obj and "look" in obj:
            obj = {"v": 1, "seed": 3.7, "s": obj}
        return apply_test_looks(obj)

    # Extract ?d=AL1-..., #d=AL1-..., or any embedded AL1-... token (also strip whitespace inside pure AL1- paste)
    m_d = re.search(r"[?&#]d=(AL1-[A-Za-z0-9_-]+)", raw)
    if m_d:
        raw = m_d.group(1)
    else:
        compact = re.sub(r"\s+", "", raw)
        if compact.startswith("AL1-"):
            raw = compact
        else:
            m_al1 = re.search(r"\b(AL1-[A-Za-z0-9_-]{20,})\b", raw)
            if m_al1:
                raw = m_al1.group(1)

    # Resolve AL- short code or https://altarloops.com/s/<id>
    m_short = re.search(
        r"(?:https?://(?:www\.)?altarloops\.com/s/|(?<![A-Za-z0-9])AL-)([a-z0-9_-]{4,16})(?:[/?#\s]|$)",
        raw,
        re.I,
    )
    if not raw.startswith("AL1-") and m_short:
        sid = m_short.group(1).lower()
        api_url = f"https://altarloops.com/api/share?id={urllib.parse.quote(sid)}"
        try:
            req = urllib.request.Request(api_url, headers={"User-Agent": "Mozilla/5.0"})
            with urllib.request.urlopen(req, timeout=15) as r:
                res = json.loads(r.read().decode("utf-8"))
            if not res.get("code"):
                raise ValueError(f"Share response missing code for AL-{sid}")
            raw = str(res["code"]).strip()
        except urllib.error.HTTPError as he:
            if he.code == 404:
                raise ValueError(f"Short code AL-{sid} was not found on altarloops.com (HTTP 404).") from he
            raise ValueError(f"Failed to resolve short code AL-{sid} (HTTP {he.code}).") from he
        except Exception as e:
            raise ValueError(f"Could not resolve short code AL-{sid}: {e}") from e

    if raw.startswith("AL1-"):
        b64 = raw[4:].replace("-", "+").replace("_", "/")
        b64 += "=" * (-len(b64) % 4)
        return apply_test_looks(json.loads(base64.urlsafe_b64decode(b64).decode("utf-8")))

    # Studio #hash format (e.g. https://altarloops.com/studio?seed=5.2#c0~...,look~7,...)
    if "~" in raw:
        seed_val = 3.7
        m_seed = re.search(r"[?&]seed=([-+]?\d*\.?\d+)", raw)
        if m_seed:
            try:
                seed_val = float(m_seed.group(1))
            except ValueError:
                pass
        frag = raw.split("#")[-1].strip()
        s_obj = {}
        defaults = bundle["DEFAULTS"]
        hexk = set(bundle["HEXK"])
        for kv in frag.split(","):
            if "~" not in kv:
                continue
            k, v = kv.split("~", 1)
            k = k.strip()
            if k not in defaults:
                continue
            if k == "kf":
                s_obj[k] = urllib.parse.unquote(v)
            elif k in hexk:
                v_hex = v.strip().lstrip("#").lower()
                if re.match(r"^[0-9a-f]{6}$", v_hex):
                    s_obj[k] = v_hex
            else:
                try:
                    s_obj[k] = float(v)
                except ValueError:
                    pass
        if not s_obj:
            raise ValueError("Hash link contained no valid Studio parameters.")
        return apply_test_looks({"v": 1, "seed": seed_val, "s": s_obj})

    raise ValueError("Unsupported input. Paste an AL1-..., AL-..., Studio URL, #hash link, or JSON.")


class MinimalCDP:
    """Zero-dependency RFC6455 WebSocket client for Chrome DevTools Protocol."""

    def __init__(self, ws_url: str):
        u = urllib.parse.urlparse(ws_url)
        self.sock = socket.create_connection((u.hostname, u.port), timeout=30)
        key = base64.b64encode(os.urandom(16)).decode()
        req = (
            f"GET {u.path} HTTP/1.1\r\n"
            f"Host: {u.hostname}:{u.port}\r\n"
            "Upgrade: websocket\r\n"
            "Connection: Upgrade\r\n"
            f"Sec-WebSocket-Key: {key}\r\n"
            "Sec-WebSocket-Version: 13\r\n\r\n"
        )
        self.sock.sendall(req.encode())
        buf = b""
        while b"\r\n\r\n" not in buf:
            buf += self.sock.recv(4096)
        self._msg_id = 0

    def _send_frame(self, payload: bytes):
        mask = os.urandom(4)
        ln = len(payload)
        hdr = bytearray([0x81])
        if ln < 126:
            hdr.append(0x80 | ln)
        elif ln < 65536:
            hdr.append(0x80 | 126)
            hdr.extend(struct.pack(">H", ln))
        else:
            hdr.append(0x80 | 127)
            hdr.extend(struct.pack(">Q", ln))
        hdr.extend(mask)
        masked = bytes(payload[i] ^ mask[i % 4] for i in range(ln))
        self.sock.sendall(bytes(hdr) + masked)

    def _recv_exact(self, n: int) -> bytes:
        out = bytearray()
        while len(out) < n:
            chunk = self.sock.recv(n - len(out))
            if not chunk:
                raise EOFError("CDP socket closed")
            out.extend(chunk)
        return bytes(out)

    def _recv_frame(self) -> str:
        msg = bytearray()
        while True:
            b1, b2 = self._recv_exact(2)
            fin = (b1 & 0x80) != 0
            opcode = b1 & 0x0F
            ln = b2 & 0x7F
            if ln == 126:
                ln = struct.unpack(">H", self._recv_exact(2))[0]
            elif ln == 127:
                ln = struct.unpack(">Q", self._recv_exact(8))[0]
            if b2 & 0x80:
                mask = self._recv_exact(4)
                raw = self._recv_exact(ln)
                data = bytes(raw[i] ^ mask[i % 4] for i in range(ln))
            else:
                data = self._recv_exact(ln)
            if opcode == 0x8:
                raise EOFError("CDP close")
            if opcode == 0x9:
                # pong
                continue
            msg.extend(data)
            if fin:
                return msg.decode("utf-8", errors="replace")

    def call(self, method: str, params: dict = None) -> dict:
        self._msg_id += 1
        mid = self._msg_id
        self._send_frame(json.dumps({"id": mid, "method": method, "params": params or {}}).encode())
        while True:
            resp = json.loads(self._recv_frame())
            if resp.get("id") == mid:
                if "error" in resp:
                    raise RuntimeError(f"CDP {method} error: {resp['error']}")
                return resp.get("result", {})

    def close(self):
        try:
            self.sock.close()
        except Exception:
            pass


def build_ffmpeg_cmd(codec: str, width: int, height: int, fps: int, input_mode: str, out_path: pathlib.Path, vflip: bool = False):
    if input_mode == "rgba":
        inp = ["-f", "rawvideo", "-pix_fmt", "rgba", "-s", f"{width}x{height}", "-r", str(fps), "-i", "-"]
    elif input_mode == "jpeg":
        inp = ["-f", "image2pipe", "-vcodec", "mjpeg", "-r", str(fps), "-i", "-"]
    else:
        inp = ["-f", "image2pipe", "-vcodec", "png", "-r", str(fps), "-i", "-"]

    vf = ["-vf", "vflip"] if (vflip and input_mode == "rgba") else []

    if codec == "h264":
        enc = [
            "-c:v", "libx264", "-pix_fmt", "yuv420p",
            "-crf", "15", "-preset", "fast",
            "-x264-params", "aq-mode=3:deblock=-1,-1",
            "-movflags", "+faststart",
        ]
    elif codec == "prores":
        enc = ["-c:v", "prores_ks", "-profile:v", "4", "-pix_fmt", "yuva444p10le"]
    elif codec == "hap":
        enc = ["-c:v", "hap", "-format", "hap"]
    else:
        raise ValueError(f"Unknown codec: {codec}")
    return [FFMPEG, "-y"] + inp + vf + enc + [str(out_path)]


def main():
    ap = argparse.ArgumentParser(description="Altar Loops Universal PoC Renderer")
    ap.add_argument("input", help="AL1-... code, AL-... short code, Studio URL, or JSON/text file")
    ap.add_argument("--out", default="poc_output.mp4", help="Output video path")
    ap.add_argument("--fps", type=int, default=30)
    ap.add_argument("--frames", type=int, default=0, help="Override total frames (default: loop * fps)")
    ap.add_argument("--width", type=int, default=0, help="Override width")
    ap.add_argument("--height", type=int, default=0, help="Override height")
    ap.add_argument("--codec", choices=["h264", "prores", "hap"], default="h264")
    ap.add_argument("--force-cdp", action="store_true", help="Force CDP screenshot capture path")
    ap.add_argument("--cdp-png", action="store_true", help="Use lossless PNG instead of JPEG in CDP path")
    ap.add_argument("--fast", action="store_true", help="Disable 2x internal supersampling for faster export")
    ap.add_argument("--angle", choices=["gl", "d3d11"], default="gl", help="ANGLE WebGL backend (gl is 10x+ faster on raytraced looks)")
    ap.add_argument("--font", action="append", default=[], help="Extra .ttf/.otf/.woff/.woff2 font file to load")
    ap.add_argument("--media", default="", help="Optional background image/video path for Look 204 (Your video)")
    ap.add_argument("--overlay", default="", help="Optional overlay image path")
    ap.add_argument("--overlay-fit", choices=["fill", "fit"], default="fill")
    ap.add_argument("--overlay-opacity", type=float, default=1.0)
    args = ap.parse_args()

    if not (ROOT / "poc_bundle.json").exists():
        subprocess.run(["node", str(ROOT / "extract_bundle.js")], check=True, cwd=str(ROOT))

    bundle = json.loads((ROOT / "poc_bundle.json").read_text(encoding="utf-8"))
    design = decode_input_to_design(args.input, bundle)
    (ROOT / "resolved_design.json").write_text(json.dumps(design), encoding="utf-8")

    # Prepare local CSS font paths (keep .css extension so browser MIME check accepts stylesheet)
    for css_name in ["text-fonts.css", "fonts.css"]:
        cp = ROOT / "studio_src" / css_name
        if cp.exists():
            fixed = cp.read_text(encoding="utf-8").replace("url(/fonts/", "url(/studio_src/fonts/")
            (ROOT / "studio_src" / css_name.replace(".css", ".local.css")).write_text(fixed, encoding="utf-8")

    s = design.get("s", {})
    t = design.get("t") or {}
    W = args.width or int(s.get("w") or 1920)
    H = args.height or int(s.get("h") or 1080)
    loop_sec = float(s.get("loop") or 40)
    total_frames = args.frames or max(1, round(loop_sec * args.fps))
    t_on = bool(t.get("on"))
    t_mode = t.get("mode", "fx")
    media_path = pathlib.Path(args.media).resolve() if args.media and pathlib.Path(args.media).is_file() else None
    overlay_path = pathlib.Path(args.overlay).resolve() if args.overlay and pathlib.Path(args.overlay).is_file() else None
    custom_fonts_css, _ = build_custom_fonts_css(ROOT / "custom_fonts", args.font)
    use_cdp = args.force_cdp or (t_on and (t_mode not in ("fx", "word") or bool(t.get("crt"))))
    needs_canvas2d = bool(overlay_path) or (t_on and (t_mode in ("fx", "word") or t.get("bg", "loop") in ("black", "green") or float(t.get("dim") or 0) > 0))
    direct_gl_read = (not use_cdp) and (not needs_canvas2d)
    out_path = pathlib.Path(args.out).resolve()
    out_path.parent.mkdir(parents=True, exist_ok=True)
    expected_bytes = W * H * 4

    cdp_fmt = "png" if args.cdp_png else "jpeg"
    ff_input_mode = cdp_fmt if use_cdp else "rgba"
    ff_cmd = build_ffmpeg_cmd(args.codec, W, H, args.fps, ff_input_mode, out_path, vflip=direct_gl_read)
    ff_log = open(ROOT / "ffmpeg.log", "wb")
    ff = subprocess.Popen(ff_cmd, stdin=subprocess.PIPE, stdout=ff_log, stderr=subprocess.STDOUT)

    done_event = threading.Event()
    lock = threading.Lock()
    state = {"count": 0, "t0": time.time(), "last_activity": time.time(), "err": None}

    class Handler(http.server.BaseHTTPRequestHandler):
        protocol_version = "HTTP/1.1"
        def log_message(self, *a): pass
        def do_GET(self):
            p = urllib.parse.urlparse(self.path).path
            if p == "/studio_src/text-fonts.css": p = "/studio_src/text-fonts.local.css"
            elif p == "/studio_src/fonts.css": p = "/studio_src/fonts.local.css"
            elif p == "/": p = "/poc_renderer.html"
            elif p == "/custom_fonts.css":
                data = custom_fonts_css.encode("utf-8")
                self.send_response(200); self.send_header("Content-Type", "text/css; charset=utf-8"); self.send_header("Content-Length", str(len(data))); self.end_headers(); self.wfile.write(data); return
            elif p == "/media_config.json":
                cfg = {
                    "media": ("/cli_media" + media_path.suffix) if media_path else None,
                    "mediaIsVideo": bool(media_path and media_path.suffix.lower() in (".mp4", ".mov", ".webm", ".m4v")),
                    "overlay": ("/cli_overlay" + overlay_path.suffix) if overlay_path else None,
                    "ovFit": args.overlay_fit,
                    "ovOp": args.overlay_opacity,
                }
                data = json.dumps(cfg).encode("utf-8")
                self.send_response(200); self.send_header("Content-Type", "application/json; charset=utf-8"); self.send_header("Content-Length", str(len(data))); self.end_headers(); self.wfile.write(data); return
            elif media_path and p == "/cli_media" + media_path.suffix:
                fp = media_path
            elif overlay_path and p == "/cli_overlay" + overlay_path.suffix:
                fp = overlay_path
            elif p.startswith("/extra_font/"):
                fname = urllib.parse.unquote(p[len("/extra_font/"):])
                fp = next((pathlib.Path(ep).resolve() for ep in args.font if pathlib.Path(ep).name == fname), None)
                if not fp or not fp.is_file():
                    self.send_error(404); return
            else:
                fp = (ROOT / urllib.parse.unquote(p.lstrip("/"))).resolve()
                if not str(fp).startswith(str(ROOT)) or not fp.is_file():
                    self.send_error(404); return
            if not fp.is_file():
                self.send_error(404); return
            data = fp.read_bytes()
            self.send_response(200)
            self.send_header("Content-Type", MIME.get(fp.suffix.lower(), "application/octet-stream"))
            self.send_header("Content-Length", str(len(data)))
            self.end_headers()
            self.wfile.write(data)
        def do_POST(self):
            parsed = urllib.parse.urlparse(self.path)
            ln = int(self.headers.get("Content-Length", "0"))
            body = self.rfile.read(ln)
            state["last_activity"] = time.time()
            if parsed.path == "/frame":
                if len(body) != expected_bytes:
                    self.send_error(400, f"bad frame size {len(body)}"); return
                with lock:
                    ff.stdin.write(body)
                    state["count"] += 1
                    if state["count"] % 150 == 1 or state["count"] == total_frames:
                        print(f"Frame {state['count']}/{total_frames} ({time.time() - state['t0']:.1f}s)", flush=True)
            elif parsed.path == "/done":
                done_event.set()
            elif parsed.path == "/log":
                print("JS:", body.decode("utf-8", errors="replace"), flush=True)
            elif parsed.path == "/err":
                if not done_event.is_set():
                    state["err"] = body.decode("utf-8", errors="replace")
                    print("BROWSER ERROR:\n" + state["err"], flush=True)
                    done_event.set()
            self.send_response(200); self.send_header("Content-Length", "0"); self.end_headers()

    class QuietServer(http.server.ThreadingHTTPServer):
        def handle_error(self, request, client_address):
            pass

    srv = QuietServer(("127.0.0.1", 0), Handler)
    port = srv.server_address[1]
    threading.Thread(target=srv.serve_forever, daemon=True).start()

    import shutil, tempfile
    ss_q = "&ss=1" if args.fast else ""
    url = f"http://127.0.0.1:{port}/poc_renderer.html?w={W}&h={H}&fps={args.fps}&frames={total_frames}&cdp={'1' if use_cdp else '0'}&glread={'1' if direct_gl_read else '0'}{ss_q}"
    chrome_dir = pathlib.Path(tempfile.mkdtemp(prefix="altar_render_"))
    chrome_cmd = [
        CHROME,
        "--headless=new",
        "--use-gl=angle", f"--use-angle={args.angle}", "--enable-webgl", "--ignore-gpu-blocklist",
        f"--window-size={W},{H}",
        "--disable-gpu-vsync",
        "--disable-background-timer-throttling",
        "--disable-renderer-backgrounding",
        f"--user-data-dir={chrome_dir}",
        "--no-first-run", "--no-default-browser-check",
    ]
    cdp_port = None
    if use_cdp:
        with socket.socket() as s_tmp:
            s_tmp.bind(("127.0.0.1", 0))
            cdp_port = s_tmp.getsockname()[1]
        chrome_cmd += [f"--remote-debugging-port={cdp_port}", "about:blank"]
    else:
        chrome_cmd += [url]

    print(f"Rendering look={s.get('look')} finish={s.get('finish')} {W}x{H} @ {args.fps}fps ({total_frames} frames, path={'CDP/' + cdp_fmt if use_cdp else ('GL' if direct_gl_read else 'RGBA')})", flush=True)
    ch = subprocess.Popen(chrome_cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

    try:
        if not use_cdp:
            # Allow long renders as long as browser stays alive and makes progress (inactivity timeout 180s)
            while True:
                if done_event.wait(timeout=1.0):
                    break
                if ch.poll() is not None:
                    break
                if time.time() - state["last_activity"] > 180:
                    raise RuntimeError("Renderer timed out with no activity for 180s")
            if state["err"]:
                raise RuntimeError(state["err"])
        else:
            # Wait for CDP endpoint
            ws_url = None
            for _ in range(50):
                try:
                    tabs = json.loads(urllib.request.urlopen(f"http://127.0.0.1:{cdp_port}/json", timeout=2).read())
                    pages = [tb for tb in tabs if tb.get("type") == "page"]
                    if pages:
                        ws_url = pages[0]["webSocketDebuggerUrl"]
                        break
                except Exception:
                    time.sleep(0.2)
            if not ws_url:
                raise RuntimeError("Could not connect to Chrome CDP")
            cdp = MinimalCDP(ws_url)
            cdp.call("Page.enable")
            cdp.call("Emulation.setDeviceMetricsOverride", {"width": W, "height": H, "deviceScaleFactor": 1, "mobile": False})
            cdp.call("Page.navigate", {"url": url})
            # Wait up to 180s for complex shaders to finish compiling
            ready_val = False
            for _ in range(1800):
                if ch.poll() is not None:
                    raise RuntimeError("Chrome process exited while initializing renderer")
                r = cdp.call("Runtime.evaluate", {"expression": "Boolean(window.__cdpReady || window.__pocError)"})
                if r.get("result", {}).get("value"):
                    ready_val = True
                    break
                time.sleep(0.1)
            err_chk = cdp.call("Runtime.evaluate", {"expression": "window.__pocError || ''"}).get("result", {}).get("value")
            if err_chk:
                raise RuntimeError(err_chk)
            if not ready_val:
                raise RuntimeError("Renderer timed out waiting for __cdpReady")
            shot_params = {"format": cdp_fmt, "fromSurface": True}
            if cdp_fmt == "jpeg":
                shot_params["quality"] = 98
            for i in range(total_frames):
                cdp.call("Runtime.evaluate", {"expression": f"window.__renderStep({i}, {args.fps})", "awaitPromise": True})
                shot = cdp.call("Page.captureScreenshot", shot_params)
                img_bytes = base64.b64decode(shot["data"])
                ff.stdin.write(img_bytes)
                state["count"] += 1
                if state["count"] % 60 == 1 or state["count"] == total_frames:
                    print(f"CDP Frame {state['count']}/{total_frames} ({time.time() - state['t0']:.1f}s)", flush=True)
            cdp.close()
    finally:
        try: ff.stdin.close()
        except Exception: pass
        ff.wait(timeout=120)
        ff_log.close()
        ch.terminate()
        try: ch.wait(timeout=3)
        except Exception: ch.kill()
        shutil.rmtree(chrome_dir, ignore_errors=True)
        srv.shutdown()

    if state["err"]:
        sys.exit(1)
    if state["count"] < total_frames:
        print(f"ERROR: Rendered only {state['count']}/{total_frames} frames", flush=True)
        sys.exit(1)
    if ff.returncode != 0:
        print((ROOT / "ffmpeg.log").read_text(errors="replace")[-1000:])
        sys.exit(ff.returncode)
    print(f"Done: {out_path} ({out_path.stat().st_size / 1e6:.2f} MB, {state['count']} frames)", flush=True)


if __name__ == "__main__":
    main()
