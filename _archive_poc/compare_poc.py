import json
import math
import pathlib
import subprocess
import struct
import zlib

ROOT = pathlib.Path(__file__).resolve().parent
FFMPEG = r"C:\Users\Connor\AppData\Local\Overwolf\Extensions\ncfplpkmiejjaklknfnkgcpapnhkggmlcppckhcb\270.0.25\obs\bin\64bit\ffmpeg.exe"
FFPROBE = r"C:\Users\Connor\AppData\Local\Overwolf\Extensions\ncfplpkmiejjaklknfnkgcpapnhkggmlcppckhcb\270.0.25\obs\bin\64bit\ffprobe.exe"
MP4 = ROOT / "poc_mesh_reeded_1920x1080.mp4"
STUDIO_SHOT = pathlib.Path(r"C:\Users\Connor\.gemini\antigravity\brain\34eabb27-a6a4-4b11-b8f6-5a93cf480670\browser_evidence\fcacba57-d0f5-4182-94dc-3afa9ff0c108\final_step_50.png")

def probe_mp4():
    cmd = [FFPROBE if pathlib.Path(FFPROBE).exists() else FFMPEG, "-v", "quiet", "-print_format", "json", "-show_format", "-show_streams", str(MP4)]
    if pathlib.Path(FFPROBE).exists():
        out = subprocess.check_output(cmd, text=True)
        info = json.loads(out)
        v = [s for s in info["streams"] if s["codec_type"] == "video"][0]
        print("MP4 Stream:", v["width"], "x", v["height"], "fps:", v["r_frame_rate"], "nb_frames:", v.get("nb_frames"), "codec:", v["codec_name"], "pix_fmt:", v["pix_fmt"], "duration:", info["format"]["duration"], "size_MB:", round(int(info["format"]["size"]) / 1e6, 2))
    else:
        r = subprocess.run([FFMPEG, "-i", str(MP4)], capture_output=True, text=True)
        print(r.stderr[-1000:])

def read_png_rgba_via_ffmpeg(path, w=None, h=None, crop=None):
    cmd = [FFMPEG, "-v", "error", "-i", str(path)]
    vf = []
    if crop:
        vf.append(f"crop={crop[2]}:{crop[3]}:{crop[0]}:{crop[1]}")
    if w and h:
        vf.append(f"scale={w}:{h}:flags=lanczos")
    if vf:
        cmd += ["-vf", ",".join(vf)]
    cmd += ["-f", "rawvideo", "-pix_fmt", "rgb24", "-"]
    raw = subprocess.check_output(cmd)
    return raw

def get_png_size(path):
    with open(path, "rb") as f:
        sig = f.read(8)
        f.read(4)
        ihdr = f.read(4)
        w, h = struct.unpack(">II", f.read(8))
        return w, h

def metrics(buf_a, buf_b, w, h, exclude_top_hud=False):
    n = w * h
    sad = 0
    sse = 0
    count = 0
    # Optional mask out top 10% where Studio HUD text & timecode sit
    y_start = int(h * 0.10) if exclude_top_hud else 0
    for y in range(y_start, h):
        row = y * w * 3
        for x in range(w):
            i = row + x * 3
            dr = buf_a[i] - buf_b[i]
            dg = buf_a[i+1] - buf_b[i+1]
            db = buf_a[i+2] - buf_b[i+2]
            sad += abs(dr) + abs(dg) + abs(db)
            sse += dr*dr + dg*dg + db*db
            count += 3
    mae = sad / count
    rmse = math.sqrt(sse / count)
    psnr = 20 * math.log10(255.0 / rmse) if rmse > 0 else 999.0
    return {"mae_255": round(mae, 2), "rmse_255": round(rmse, 2), "psnr_db": round(psnr, 2), "mae_pct": round(mae / 255 * 100, 2)}

def main():
    probe_mp4()
    sw, sh = get_png_size(STUDIO_SHOT)
    print("Studio screenshot size:", sw, "x", sh)
    # In final_step_50.png (1280x900), canvas#studio-gl boundingBox was x=29.5, y=238.5, w=717.75, h=402.86
    # Wait: scale factor if screenshot is 1024x720 vs 1280x900! Let's check sw/1280
    sx = sw / 1280.0
    sy = sh / 900.0
    cx = round(29.5 * sx)
    cy = round(238.5 * sy)
    cw = round(717.75 * sx)
    ch = round(402.86 * sy)
    print(f"Cropping Studio preview at ({cx}, {cy}, {cw}x{ch})")

    # Save cropped studio preview for inspection
    studio_crop_png = ROOT / "poc_frames" / "studio_ref_0978_crop.png"
    subprocess.run([FFMPEG, "-y", "-v", "error", "-i", str(STUDIO_SHOT), "-vf", f"crop={cw}:{ch}:{cx}:{cy}", str(studio_crop_png)], check=True)

    # Compare against PoC frame_0978.png (t = 32.6s, matching 00:32:18 / 40s)
    poc_978 = ROOT / "poc_frames" / "frame_0978.png"
    poc_978_scaled = ROOT / "poc_frames" / "poc_0978_scaled.png"
    subprocess.run([FFMPEG, "-y", "-v", "error", "-i", str(poc_978), "-vf", f"scale={cw}:{ch}:flags=lanczos", str(poc_978_scaled)], check=True)

    buf_studio = read_png_rgba_via_ffmpeg(studio_crop_png)
    buf_poc = read_png_rgba_via_ffmpeg(poc_978_scaled)
    print("Studio vs PoC (frame 978 / t=32.6s) full:", metrics(buf_studio, buf_poc, cw, ch, exclude_top_hud=False))
    print("Studio vs PoC (frame 978 / t=32.6s) excl top 10% HUD:", metrics(buf_studio, buf_poc, cw, ch, exclude_top_hud=True))

    # Create side-by-side comparison PNG (Top: Studio crop | PoC scaled; Bottom: 4x amplified absdiff)
    sbs_png = ROOT / "poc_frames" / "comparison_studio_vs_poc.png"
    subprocess.run([
        FFMPEG, "-y", "-v", "error",
        "-i", str(studio_crop_png),
        "-i", str(poc_978_scaled),
        "-filter_complex",
        "[0:v][1:v]hstack=inputs=2[top];[0:v][1:v]blend=all_mode=difference,lutrgb=r='clip(val*4,0,255)':g='clip(val*4,0,255)':b='clip(val*4,0,255)'[diff];[diff]pad=iw*2:ih:0:0[diffw];[top][diffw]vstack=inputs=2",
        str(sbs_png)
    ], check=True)
    print("Saved side-by-side + 4x diff:", sbs_png)

    # Loop seamlessness: frame_0000 vs frame_1199 (1/30s before wrap)
    b0 = read_png_rgba_via_ffmpeg(ROOT / "poc_frames" / "frame_0000.png")
    b1199 = read_png_rgba_via_ffmpeg(ROOT / "poc_frames" / "frame_1199.png")
    print("Loop seam (frame 0000 vs frame 1199, 1920x1080):", metrics(b0, b1199, 1920, 1080))

if __name__ == "__main__":
    main()
