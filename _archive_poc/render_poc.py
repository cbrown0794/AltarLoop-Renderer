import http.server
import pathlib
import subprocess
import sys
import threading
import time
import urllib.parse

ROOT = pathlib.Path(__file__).resolve().parent
FFMPEG = r"C:\Users\Connor\AppData\Local\Overwolf\Extensions\ncfplpkmiejjaklknfnkgcpapnhkggmlcppckhcb\270.0.25\obs\bin\64bit\ffmpeg.exe"
CHROME = r"C:\Program Files\Google\Chrome\Application\chrome.exe"
OUT_MP4 = ROOT / "poc_mesh_reeded_1920x1080.mp4"
SAVE_FRAMES = {0, 300, 600, 900, 978, 1199}
FRAMES_DIR = ROOT / "poc_frames"
FRAMES_DIR.mkdir(exist_ok=True)

FPS = 30
WIDTH, HEIGHT = 1920, 1080
EXPECTED_BYTES = WIDTH * HEIGHT * 4

MIME = {
    ".html": "text/html; charset=utf-8",
    ".js": "application/javascript; charset=utf-8",
    ".css": "text/css; charset=utf-8",
    ".json": "application/json; charset=utf-8",
    ".txt": "text/plain; charset=utf-8",
    ".woff": "font/woff",
    ".woff2": "font/woff2",
}

def main():
    subprocess.run([sys.executable, str(ROOT / "build_shader_bundle.py")], check=True, cwd=str(ROOT))

    # Fix CSS font paths so /studio_src/text-fonts.css loads /studio_src/fonts/...
    css_path = ROOT / "studio_src" / "text-fonts.css"
    css_fixed = css_path.read_text(encoding="utf-8").replace("url(/fonts/", "url(/studio_src/fonts/")
    (ROOT / "studio_src" / "text-fonts-local.css").write_text(css_fixed, encoding="utf-8")

    ff_cmd = [
        FFMPEG, "-y",
        "-f", "rawvideo", "-pix_fmt", "rgba",
        "-s", f"{WIDTH}x{HEIGHT}", "-r", str(FPS),
        "-i", "-",
        "-c:v", "libx264", "-pix_fmt", "yuv420p",
        "-crf", "16", "-preset", "fast",
        "-movflags", "+faststart",
        str(OUT_MP4),
    ]
    ff_log = open(ROOT / "ffmpeg.log", "wb")
    ff = subprocess.Popen(ff_cmd, stdin=subprocess.PIPE, stdout=ff_log, stderr=subprocess.STDOUT)

    done_event = threading.Event()
    lock = threading.Lock()
    state = {"count": 0, "t0": time.time(), "err": None}

    class Handler(http.server.BaseHTTPRequestHandler):
        protocol_version = "HTTP/1.1"
        def log_message(self, fmt, *args):
            pass

        def do_GET(self):
            p = urllib.parse.urlparse(self.path).path
            if p == "/studio_src/text-fonts.css":
                p = "/studio_src/text-fonts-local.css"
            if p == "/":
                p = "/poc_renderer.html"
            fp = (ROOT / p.lstrip("/")).resolve()
            if not str(fp).startswith(str(ROOT)) or not fp.is_file():
                self.send_error(404)
                return
            data = fp.read_bytes()
            self.send_response(200)
            self.send_header("Content-Type", MIME.get(fp.suffix.lower(), "application/octet-stream"))
            self.send_header("Content-Length", str(len(data)))
            self.end_headers()
            self.wfile.write(data)

        def do_POST(self):
            parsed = urllib.parse.urlparse(self.path)
            if parsed.path == "/frame":
                qs = urllib.parse.parse_qs(parsed.query)
                idx = int(qs["i"][0])
                ln = int(self.headers["Content-Length"])
                buf = self.rfile.read(ln)
                if len(buf) != EXPECTED_BYTES:
                    self.send_error(400, f"bad frame size {len(buf)}")
                    return
                with lock:
                    ff.stdin.write(buf)
                    state["count"] += 1
                    if idx in SAVE_FRAMES:
                        (FRAMES_DIR / f"frame_{idx:04d}.rgba").write_bytes(buf)
                    if state["count"] % 150 == 0 or idx == 0:
                        el = time.time() - state["t0"]
                        print(f"Frame {idx} ({state['count']} received, {el:.1f}s elapsed)", flush=True)
                self.send_response(200)
                self.send_header("Content-Length", "0")
                self.end_headers()
            elif parsed.path == "/done":
                self.send_response(200)
                self.send_header("Content-Length", "0")
                self.end_headers()
                done_event.set()
            elif parsed.path == "/log":
                ln = int(self.headers.get("Content-Length", "0"))
                print("JS:", self.rfile.read(ln).decode("utf-8", errors="replace"), flush=True)
                self.send_response(200)
                self.send_header("Content-Length", "0")
                self.end_headers()
            elif parsed.path == "/err":
                ln = int(self.headers.get("Content-Length", "0"))
                msg = self.rfile.read(ln).decode("utf-8", errors="replace")
                print("BROWSER ERROR:\n" + msg, flush=True)
                state["err"] = msg
                self.send_response(200)
                self.send_header("Content-Length", "0")
                self.end_headers()
                done_event.set()
            else:
                self.send_error(404)

    srv = http.server.ThreadingHTTPServer(("127.0.0.1", 0), Handler)
    port = srv.server_address[1]
    srv_thread = threading.Thread(target=srv.serve_forever, daemon=True)
    srv_thread.start()

    frames_arg = int(sys.argv[1]) if len(sys.argv) > 1 else 1200
    url = f"http://127.0.0.1:{port}/poc_renderer.html?frames={frames_arg}"
    chrome_dir = ROOT / ".chrome_tmp"
    chrome_dir.mkdir(exist_ok=True)
    chrome_cmd = [
        CHROME,
        "--use-gl=angle",
        "--use-angle=d3d11",
        "--enable-webgl",
        "--ignore-gpu-blocklist",
        "--window-size=1920,1080",
        "--window-position=-32000,-32000",
        "--disable-gpu-vsync",
        "--disable-background-timer-throttling",
        "--disable-renderer-backgrounding",
        f"--user-data-dir={chrome_dir}",
        "--no-first-run",
        "--no-default-browser-check",
        f"--app={url}",
    ]
    print("Launching headless Chrome ->", url, flush=True)
    ch = subprocess.Popen(chrome_cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE)

    # Wait while monitoring Chrome process
    deadline = time.time() + 300
    ok = False
    while time.time() < deadline:
        if done_event.wait(timeout=1.0):
            ok = True
            break
        rc = ch.poll()
        if rc is not None:
            print("Chrome exited early with rc=", rc, flush=True)
            print("Chrome stderr:", ch.stderr.read().decode("utf-8", errors="replace")[-1500:], flush=True)
            break
    print("Done event:", ok, "Total frames:", state["count"], flush=True)

    try:
        ff.stdin.close()
    except Exception:
        pass
    ff.wait(timeout=120)
    ff_log.close()
    print("ffmpeg exit:", ff.returncode, flush=True)
    if ff.returncode != 0:
        print((ROOT / "ffmpeg.log").read_text(errors="replace")[-1000:])

    ch.terminate()
    try:
        ch.wait(timeout=5)
    except Exception:
        ch.kill()
    srv.shutdown()

    # Convert saved RGBA keyframes to PNG via ffmpeg
    for idx in sorted(SAVE_FRAMES):
        rgba = FRAMES_DIR / f"frame_{idx:04d}.rgba"
        if rgba.exists():
            png = FRAMES_DIR / f"frame_{idx:04d}.png"
            subprocess.run([
                FFMPEG, "-y", "-f", "rawvideo", "-pix_fmt", "rgba",
                "-s", f"{WIDTH}x{HEIGHT}", "-i", str(rgba), str(png)
            ], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            rgba.unlink()

    if OUT_MP4.exists():
        print("Output MP4:", OUT_MP4, OUT_MP4.stat().st_size, "bytes", flush=True)

if __name__ == "__main__":
    main()
