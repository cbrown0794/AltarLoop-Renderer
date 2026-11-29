import base64
import json
import pathlib
import re

txt = pathlib.Path("studio.js").read_text(encoding="utf-8", errors="replace")
lines = txt.splitlines()

l181 = lines[180]
m = re.search(r'"([A-Za-z0-9+/=]{1000,})",\s*\[([0-9,\s]+)\]', l181)
assert m, "Could not match FRAG in L181"
b = base64.b64decode(m.group(1))
k = [int(x.strip()) for x in m.group(2).split(",")]
frag = bytes(b[i] ^ k[i % len(k)] for i in range(len(b))).decode("utf-8")
alq = re.search(r'var ALQ = "(\d+)"', lines[179]).group(1)
frag = frag.replace("731904.118", alq[:6] + "." + alq[6:])
print("Decoded FRAG len:", len(frag), "lines:", frag.count("\n") + 1)
pathlib.Path("studio_src/frag_decoded.glsl").write_text(frag, encoding="utf-8")

design = json.loads(pathlib.Path("design.json").read_text(encoding="utf-8"))
st = design["s"]
dyn_line = re.compile(r"^ ?if\((d[yf][A-Z]\w*)>\.001\)")
out = []
skip = False
for l in frag.split("\n"):
    mm = re.match(r"^ if\((look|finish)==(\d+)(\)|&&)", l)
    if mm:
        skip = int(mm.group(2)) != (7 if mm.group(1) == "look" else 1)
    elif not l.startswith("  "):
        skip = False
    if not skip:
        dm = dyn_line.match(l)
        if dm and not (float(st.get(dm.group(1), 0)) > 0.001):
            continue
        out.append(l)

mesh_reeded = "\n".join(out).replace("uniform int look, finish;", "const int look=7;const int finish=1;")
pathlib.Path("studio_src/mesh_reeded_raw.glsl").write_text(mesh_reeded, encoding="utf-8")
print("mesh_reeded_raw.glsl len:", len(mesh_reeded), "lines:", mesh_reeded.count("\n") + 1)
