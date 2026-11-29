import base64
import http.server
import json
import pathlib
import re
import subprocess
import sys
import threading
import time
import urllib.parse

from render_app import decode_input_to_design, MIME, build_custom_fonts_css

ROOT = pathlib.Path(__file__).resolve().parent
CHROME = r"C:\Program Files\Google\Chrome\Application\chrome.exe"
OUT_DIR = ROOT / "outputs"
CUSTOM_FONTS_DIR = ROOT / "custom_fonts"
MEDIA_DIR = ROOT / "media_cache"
for _d in (OUT_DIR, CUSTOM_FONTS_DIR, MEDIA_DIR):
    _d.mkdir(exist_ok=True)


def main():
    if not (ROOT / "poc_bundle.json").exists():
        subprocess.run(["node", str(ROOT / "extract_bundle.js")], check=True, cwd=str(ROOT))
    bundle = json.loads((ROOT / "poc_bundle.json").read_text(encoding="utf-8"))
    for css_name in ["text-fonts.css", "fonts.css"]:
        cp = ROOT / "studio_src" / css_name
        if cp.exists():
            fixed = cp.read_text(encoding="utf-8").replace("url(/fonts/", "url(/studio_src/fonts/")
            (ROOT / "studio_src" / css_name.replace(".css", ".local.css")).write_text(fixed, encoding="utf-8")

    media_state = {"media": None, "mediaIsVideo": False, "mediaName": "", "overlay": None, "overlayName": "", "ovFit": "fill", "ovOp": 1.0}
    job = {
        "running": False, "log": "", "outFile": None, "exitCode": None,
        "frame": 0, "totalFrames": 0, "phase": "Idle", "pct": 0, "elapsed": 0.0,
    }
    active_proc = {"proc": None, "cancelled": False}
    lock = threading.Lock()

    def current_fonts():
        css, meta = build_custom_fonts_css(CUSTOM_FONTS_DIR)
        return css, meta

    def inspect_design_fonts(t_obj: dict) -> list:
        _, custom_meta = current_fonts()
        custom_keys = {m["key"] for m in custom_meta}
        bundled = set((bundle.get("TEXT_FONTS") or {}).keys())
        used = []
        seen = set()
        for fld in ("font", "tfont", "wfont", "fxFont"):
            k = (t_obj or {}).get(fld)
            if not k or k in seen:
                continue
            seen.add(k)
            if k in bundled:
                fam = bundle["TEXT_FONTS"][k][0]
                used.append({"key": k, "label": fam, "source": "bundled"})
            elif isinstance(k, str) and k.startswith("f:"):
                fam = k[2:].split("|")[0]
                src = "custom-file" if k in custom_keys else "system-or-missing"
                used.append({"key": k, "label": fam, "source": src})
        return used

    def run_render_job(params):
        out_name = pathlib.Path(params["outName"]).name
        out_path = OUT_DIR / out_name
        total_est = int(params.get("frames") or 0)
        if total_est <= 0:
            try:
                cur_d = json.loads((ROOT / "resolved_design.json").read_text(encoding="utf-8"))
                total_est = max(1, round(float((cur_d.get("s") or {}).get("loop") or 40) * int(params["fps"])))
            except Exception:
                total_est = 0

        cmd = [
            sys.executable, str(ROOT / "render_app.py"), str(ROOT / "resolved_design.json"),
            "--out", str(out_path),
            "--width", str(int(params["width"])),
            "--height", str(int(params["height"])),
            "--fps", str(int(params["fps"])),
            "--frames", str(int(params["frames"])),
            "--codec", params["codec"],
            "--angle", "gl",
        ]
        if params.get("fast"):
            cmd.append("--fast")
        if media_state["media"]:
            cmd.extend(["--media", str(MEDIA_DIR / media_state["media"])])
        if media_state["overlay"]:
            cmd.extend([
                "--overlay", str(MEDIA_DIR / media_state["overlay"]),
                "--overlay-fit", media_state["ovFit"],
                "--overlay-opacity", str(media_state["ovOp"]),
            ])

        t_start = time.time()
        with lock:
            active_proc["cancelled"] = False
            job.update({
                "running": True,
                "log": "$ " + " ".join(cmd) + "\n",
                "outFile": out_name,
                "exitCode": None,
                "frame": 0,
                "totalFrames": total_est,
                "phase": "Launching headless Chromium...",
                "pct": 0,
                "elapsed": 0.0,
            })

        proc = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, cwd=str(ROOT))
        with lock:
            active_proc["proc"] = proc

        frame_re = re.compile(r"(?:CDP )?Frame (\d+)/(\d+)")
        for line in proc.stdout:
            with lock:
                job["log"] += line
                job["elapsed"] = round(time.time() - t_start, 1)
                m_f = frame_re.search(line)
                if m_f:
                    cur_f, tot_f = int(m_f.group(1)), int(m_f.group(2))
                    job["frame"] = cur_f
                    job["totalFrames"] = tot_f
                    job["pct"] = min(100, round(cur_f / max(1, tot_f) * 100))
                    job["phase"] = f"Rendering frame {cur_f}/{tot_f}"
                elif line.startswith("JS: "):
                    job["phase"] = line[4:].strip()[:80]
                elif line.startswith("Rendering "):
                    job["phase"] = "Initializing renderer..."

        rc = proc.wait()
        with lock:
            active_proc["proc"] = None
            job["running"] = False
            job["elapsed"] = round(time.time() - t_start, 1)
            if active_proc["cancelled"]:
                job["exitCode"] = -1
                job["phase"] = "Cancelled"
                job["log"] += "\n[Cancelled by user]\n"
            else:
                job["exitCode"] = rc
                if rc == 0:
                    job["pct"] = 100
                    job["phase"] = f"Completed in {job['elapsed']}s"
                else:
                    job["phase"] = f"Failed (exit {rc})"

    class GuiHandler(http.server.BaseHTTPRequestHandler):
        protocol_version = "HTTP/1.1"
        def log_message(self, *a): pass

        def send_json(self, code, obj):
            data = json.dumps(obj).encode("utf-8")
            self.send_response(code)
            self.send_header("Content-Type", "application/json; charset=utf-8")
            self.send_header("Content-Length", str(len(data)))
            self.end_headers()
            self.wfile.write(data)

        def do_GET(self):
            p = urllib.parse.urlparse(self.path).path
            if p == "/":
                p = "/gui.html"
            elif p == "/api/default":
                txt = (ROOT / "al1_clean.txt").read_bytes() if (ROOT / "al1_clean.txt").exists() else b""
                self.send_response(200)
                self.send_header("Content-Type", "text/plain; charset=utf-8")
                self.send_header("Content-Length", str(len(txt)))
                self.end_headers()
                self.wfile.write(txt)
                return
            elif p == "/api/status":
                with lock:
                    snap = dict(job)
                self.send_json(200, snap)
                return
            elif p == "/api/fonts":
                _, meta = current_fonts()
                self.send_json(200, {"fonts": meta})
                return
            elif p == "/custom_fonts.css":
                css, _ = current_fonts()
                data = css.encode("utf-8")
                self.send_response(200)
                self.send_header("Content-Type", "text/css; charset=utf-8")
                self.send_header("Content-Length", str(len(data)))
                self.end_headers()
                self.wfile.write(data)
                return
            elif p == "/media_config.json":
                cfg = {
                    "media": ("/media_cache/" + media_state["media"]) if media_state["media"] else None,
                    "mediaIsVideo": media_state["mediaIsVideo"],
                    "mediaName": media_state["mediaName"],
                    "overlay": ("/media_cache/" + media_state["overlay"]) if media_state["overlay"] else None,
                    "overlayName": media_state["overlayName"],
                    "ovFit": media_state["ovFit"],
                    "ovOp": media_state["ovOp"],
                }
                self.send_json(200, cfg)
                return
            elif p == "/studio_src/text-fonts.css":
                p = "/studio_src/text-fonts.local.css"
            elif p == "/studio_src/fonts.css":
                p = "/studio_src/fonts.local.css"

            fp = (ROOT / urllib.parse.unquote(p.lstrip("/"))).resolve()
            if not str(fp).startswith(str(ROOT)) or not fp.is_file():
                self.send_error(404); return
            data = fp.read_bytes()
            mt = MIME.get(fp.suffix.lower(), "application/octet-stream")
            self.send_response(200)
            self.send_header("Content-Type", mt)
            self.send_header("Content-Length", str(len(data)))
            self.end_headers()
            self.wfile.write(data)

        def do_POST(self):
            p = urllib.parse.urlparse(self.path).path
            ln = int(self.headers.get("Content-Length", "0"))
            body = self.rfile.read(ln)
            if p == "/api/load":
                try:
                    raw = json.loads(body.decode("utf-8"))["input"]
                    d = decode_input_to_design(raw, bundle)
                    if bundle.get("TEST_LOOKS"):
                        s_map = d.get("s", {})
                        if isinstance(s_map, dict) and "look" in s_map:
                            try:
                                lk_key = str(int(round(float(s_map["look"]))))
                                if lk_key in bundle["TEST_LOOKS"]:
                                    s_map["look"] = bundle["TEST_LOOKS"][lk_key]
                            except (TypeError, ValueError):
                                pass
                    (ROOT / "resolved_design.json").write_text(json.dumps(d), encoding="utf-8")
                    s = d.get("s", {})
                    t = d.get("t") or {}
                    lk = max(0, min(len(bundle["LOOKS"]) - 1, int(round(float(s.get("look", 0))))))
                    fn = max(0, min(len(bundle["FINISHES"]) - 1, int(round(float(s.get("finish", 0))))))
                    summary = {
                        "look": lk,
                        "lookName": bundle["LOOKS"][lk],
                        "finish": fn,
                        "finishName": bundle["FINISHES"][fn],
                        "loop": s.get("loop", 40),
                        "w": s.get("w", 1920),
                        "h": s.get("h", 1080),
                        "seed": d.get("seed", 3.7),
                        "textOn": bool(t.get("on")),
                        "textMode": t.get("mode", "fx"),
                        "fontsUsed": inspect_design_fonts(t) if t.get("on") else [],
                    }
                    self.send_json(200, {"ok": True, "summary": summary})
                except Exception as e:
                    self.send_json(400, {"ok": False, "error": str(e)})
            elif p == "/api/render":
                with lock:
                    if job["running"]:
                        self.send_json(409, {"ok": False, "error": "A render is already running"})
                        return
                params = json.loads(body.decode("utf-8"))
                threading.Thread(target=run_render_job, args=(params,), daemon=True).start()
                self.send_json(200, {"ok": True})
            elif p == "/api/cancel":
                with lock:
                    proc = active_proc.get("proc")
                    if proc and proc.poll() is None:
                        active_proc["cancelled"] = True
                        proc.terminate()
                self.send_json(200, {"ok": True})
            elif p == "/api/fonts":
                try:
                    req = json.loads(body.decode("utf-8"))
                    fname = pathlib.Path(req["name"]).name
                    raw_bytes = base64.b64decode(req["dataB64"])
                    (CUSTOM_FONTS_DIR / fname).write_bytes(raw_bytes)
                    _, meta = current_fonts()
                    self.send_json(200, {"ok": True, "fonts": meta})
                except Exception as e:
                    self.send_json(400, {"ok": False, "error": str(e)})
            elif p == "/api/media":
                try:
                    req = json.loads(body.decode("utf-8"))
                    kind = req.get("kind")
                    if kind == "clear":
                        media_state.update({"media": None, "mediaIsVideo": False, "mediaName": "", "overlay": None, "overlayName": ""})
                    elif kind in ("media", "overlay"):
                        fname = pathlib.Path(req["name"]).name
                        suf = pathlib.Path(fname).suffix.lower() or ".png"
                        out_name = f"user_{kind}{suf}"
                        for old in MEDIA_DIR.glob(f"user_{kind}.*"):
                            old.unlink(missing_ok=True)
                        (MEDIA_DIR / out_name).write_bytes(base64.b64decode(req["dataB64"]))
                        if kind == "media":
                            media_state["media"] = out_name
                            media_state["mediaName"] = fname
                            media_state["mediaIsVideo"] = suf in (".mp4", ".mov", ".webm", ".m4v")
                        else:
                            media_state["overlay"] = out_name
                            media_state["overlayName"] = fname
                            if "ovFit" in req: media_state["ovFit"] = req["ovFit"]
                            if "ovOp" in req: media_state["ovOp"] = float(req["ovOp"])
                    elif kind == "ov_opts":
                        if "ovFit" in req: media_state["ovFit"] = req["ovFit"]
                        if "ovOp" in req: media_state["ovOp"] = float(req["ovOp"])
                    self.send_json(200, {"ok": True, "media": media_state})
                except Exception as e:
                    self.send_json(400, {"ok": False, "error": str(e)})
            elif p == "/api/open-outputs":
                try:
                    subprocess.Popen(["explorer.exe", str(OUT_DIR)])
                except Exception:
                    pass
                self.send_json(200, {"ok": True})
            elif p == "/log":
                self.send_response(200); self.send_header("Content-Length", "0"); self.end_headers()
            elif p == "/err":
                print("PREVIEW ERROR:", body.decode("utf-8", errors="replace"), flush=True)
                self.send_response(200); self.send_header("Content-Length", "0"); self.end_headers()
            else:
                self.send_error(404)

    class QuietServer(http.server.ThreadingHTTPServer):
        def handle_error(self, request, client_address): pass

    srv = QuietServer(("127.0.0.1", 0), GuiHandler)
    port = srv.server_address[1]
    url = f"http://127.0.0.1:{port}/"
    print("Altar Loops Studio PoC Renderer running at:", url, flush=True)

    if "--no-browser" not in sys.argv:
        chrome_dir = ROOT / ".chrome_gui"
        chrome_dir.mkdir(exist_ok=True)
        subprocess.Popen([
            CHROME,
            "--use-gl=angle", "--use-angle=gl", "--enable-webgl", "--ignore-gpu-blocklist",
            f"--app={url}", "--window-size=1440,880",
            f"--user-data-dir={chrome_dir}", "--no-first-run", "--no-default-browser-check",
        ], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

    try:
        srv.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        srv.shutdown()


if __name__ == "__main__":
    main()
