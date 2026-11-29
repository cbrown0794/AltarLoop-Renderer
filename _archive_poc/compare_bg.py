import math
import pathlib
import subprocess
import threading
import time
import http.server
import urllib.parse

ROOT = pathlib.Path(__file__).resolve().parent
FFMPEG = r"C:\Users\Connor\AppData\Local\Overwolf\Extensions\ncfplpkmiejjaklknfnkgcpapnhkggmlcppckhcb\270.0.25\obs\bin\64bit\ffmpeg.exe"
CHROME = r"C:\Program Files\Google\Chrome\Application\chrome.exe"
BG_DIR = ROOT / "poc_bg_frames"
BG_DIR.mkdir(exist_ok=True)
FINAL63 = pathlib.Path(r"C:\Users\Connor\.gemini\antigravity\brain\34eabb27-a6a4-4b11-b8f6-5a93cf480670\browser_evidence\fcacba57-d0f5-4182-94dc-3afa9ff0c108\final_step_63.png")

MIME = {
    ".html": "text/html; charset=utf-8",
    ".js": "application/javascript; charset=utf-8",
    ".css": "text/css; charset=utf-8",
    ".json": "application/json; charset=utf-8",
    ".txt": "text/plain; charset=utf-8",
    ".woff": "font/woff",
    ".woff2": "font/woff2",
}

def render_subset(frame_list, notext=True, tag="bg"):
    done = threading.Event()
    class H(http.server.BaseHTTPRequestHandler):
        protocol_version = "HTTP/1.1"
        def log_message(self, *a): pass
        def do_GET(self):
            p = urllib.parse.urlparse(self.path).path
            if p == "/studio_src/text-fonts.css": p = "/studio_src/text-fonts-local.css"
            fp = (ROOT / p.lstrip("/")).resolve()
            if not fp.is_file(): self.send_error(404); return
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
            if parsed.path == "/frame":
                i = int(urllib.parse.parse_qs(parsed.query)["i"][0])
                rgba = BG_DIR / f"{tag}_{i:04d}.rgba"
                rgba.write_bytes(body)
                png = BG_DIR / f"{tag}_{i:04d}.png"
                subprocess.run([FFMPEG, "-y", "-v", "error", "-f", "rawvideo", "-pix_fmt", "rgba", "-s", "1920x1080", "-i", str(rgba), str(png)], check=True)
                rgba.unlink()
            elif parsed.path == "/done":
                done.set()
            self.send_response(200); self.send_header("Content-Length", "0"); self.end_headers()

    srv = http.server.ThreadingHTTPServer(("127.0.0.1", 0), H)
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    port = srv.server_address[1]
    url = f"http://127.0.0.1:{port}/poc_renderer.html?list={','.join(map(str, frame_list))}&notext={'1' if notext else '0'}"
    ch = subprocess.Popen([
        CHROME, "--use-gl=angle", "--use-angle=d3d11", "--enable-webgl", "--ignore-gpu-blocklist",
        "--window-size=1920,1080", "--window-position=-32000,-32000",
        f"--user-data-dir={ROOT / '.chrome_tmp'}", "--no-first-run", "--no-default-browser-check", f"--app={url}"
    ], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    done.wait(timeout=60)
    ch.terminate()
    try: ch.wait(timeout=3)
    except: ch.kill()
    srv.shutdown()

def rgb_bytes(path, vf=None):
    cmd = [FFMPEG, "-v", "error", "-i", str(path)]
    if vf: cmd += ["-vf", vf]
    cmd += ["-f", "rawvideo", "-pix_fmt", "rgb24", "-"]
    return subprocess.check_output(cmd)

def metrics(a, b, w, h, y0=0):
    sad = sse = cnt = 0
    for y in range(y0, h):
        row = y * w * 3
        for x in range(w):
            i = row + x * 3
            dr, dg, db = a[i]-b[i], a[i+1]-b[i+1], a[i+2]-b[i+2]
            sad += abs(dr)+abs(dg)+abs(db)
            sse += dr*dr+dg*dg+db*db
            cnt += 3
    mae = sad / cnt
    rmse = math.sqrt(sse / cnt)
    psnr = 20 * math.log10(255.0 / rmse) if rmse > 0 else 999.0
    return {"mae_255": round(mae, 2), "rmse_255": round(rmse, 2), "psnr_db": round(psnr, 2), "mae_pct": round(mae/255*100, 2)}

def main():
    render_subset([0, 20, 1200], notext=True, tag="bg")
    render_subset([0, 1200], notext=False, tag="full")

    # Loop seamlessness at exact t=0.0s vs t=40.0s
    a0 = rgb_bytes(BG_DIR / "bg_0000.png")
    a40 = rgb_bytes(BG_DIR / "bg_1200.png")
    print("BG-only exact loop seam (t=0.0s vs t=40.0s, 1920x1080):", metrics(a0, a40, 1920, 1080))

    f0 = rgb_bytes(BG_DIR / "full_0000.png")
    f40 = rgb_bytes(BG_DIR / "full_1200.png")
    print("Full (BG+TextFX) loop seam (t=0.0s vs t=40.0s, 1920x1080):", metrics(f0, f40, 1920, 1080))

    # Compare final_step_63.png (00:00:20 / 40s, no text) against bg_0020.png!
    # final_step_63.png is 768x768? Let's inspect its dimensions via ffmpeg or crop
    # Actually let's probe final_step_63.png size
    import struct
    with open(FINAL63, "rb") as f:
        f.read(16)
        sw, sh = struct.unpack(">II", f.read(8))
    print("final_step_63.png size:", sw, "x", sh)
    # Detect preview box in final_step_63.png by finding the orange top row of the canvas!
    raw63 = rgb_bytes(FINAL63)
    # Find rows with bright orange border/content near bottom half
    # Let's check row brightness
    ys = []
    for y in range(sh):
        row = raw63[y*sw*3:(y+1)*sw*3]
        # sample center x
        r, g, b = row[(sw//2)*3], row[(sw//2)*3+1], row[(sw//2)*3+2]
        if r > 80 and r > b * 2:
            ys.append(y)
    y_top = min(ys)
    # Find x_left and x_right on y = y_top + 40
    ym = y_top + 40
    xs = [x for x in range(sw) if raw63[(ym*sw+x)*3] > 30]
    x_left, x_right = min(xs), max(xs)
    cw = x_right - x_left + 1
    ch = round(cw * 9 / 16)
    if y_top + ch > sh:
        ch = sh - y_top
    print(f"Detected Studio canvas in final_step_63.png: x={x_left}, y={y_top}, {cw}x{ch}")

    studio_bg = BG_DIR / "studio_bg_crop.png"
    poc_bg = BG_DIR / "poc_bg_0020_crop.png"
    subprocess.run([FFMPEG, "-y", "-v", "error", "-i", str(FINAL63), "-vf", f"crop={cw}:{ch}:{x_left}:{y_top}", str(studio_bg)], check=True)
    # Note: final_step_63 clipped bottom of canvas at sh if y_top + cw*9/16 > sh, so match exact cropped region!
    full_ch = round(cw * 9 / 16)
    subprocess.run([FFMPEG, "-y", "-v", "error", "-i", str(BG_DIR / "bg_0020.png"), "-vf", f"scale={cw}:{full_ch}:flags=lanczos,crop={cw}:{ch}:0:0", str(poc_bg)], check=True)

    b_st = rgb_bytes(studio_bg)
    b_pc = rgb_bytes(poc_bg)
    print("Studio BG vs PoC BG (t=0.667s / 00:00:20, excl top 12% HUD):", metrics(b_st, b_pc, cw, ch, y0=int(ch*0.12)))

    # Save side-by-side + 8x diff
    sbs = BG_DIR / "bg_comparison_0020.png"
    subprocess.run([
        FFMPEG, "-y", "-v", "error", "-i", str(studio_bg), "-i", str(poc_bg),
        "-filter_complex", "[0:v][1:v]hstack=inputs=2[top];[0:v][1:v]blend=all_mode=difference,lutrgb=r='clip(val*8,0,255)':g='clip(val*8,0,255)':b='clip(val*8,0,255)'[diff];[diff]pad=iw*2:ih:0:0[dw];[top][dw]vstack=inputs=2",
        str(sbs)
    ], check=True)
    print("Saved BG comparison:", sbs)

if __name__ == "__main__":
    main()
