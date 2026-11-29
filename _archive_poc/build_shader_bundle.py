import base64
import json
import pathlib
import re

studio_txt = pathlib.Path("studio.js").read_text(encoding="utf-8", errors="replace")
lines = studio_txt.splitlines()

# 1. Decode FRAG
l181 = lines[180]
m = re.search(r'"([A-Za-z0-9+/=]{1000,})",\s*\[([0-9,\s]+)\]', l181)
b = base64.b64decode(m.group(1))
k = [int(x.strip()) for x in m.group(2).split(",")]
frag = bytes(b[i] ^ k[i % len(k)] for i in range(len(b))).decode("utf-8")
alq = re.search(r'var ALQ = "(\d+)"', lines[179]).group(1)
frag = frag.replace("731904.118", alq[:6] + "." + alq[6:])

# 2. Extract POST shader from lines 226-248
post_lines = lines[225:248]
# Actually evaluate or extract the exact JS string array for POST
post_js = "\n".join(post_lines)
post_strs = re.findall(r'"((?:[^"\\]|\\.)*)"', post_js[:-1])  # exclude .join("\n")
post_glsl = "\n".join(bytes(s, "utf-8").decode("unicode_escape") for s in post_strs)

# 3. Extract UNIFORMS list from L325
u_line = lines[324]
u_lists = re.findall(r'\[([^\]]+)\]', u_line)
uniforms = []
for ul in u_lists:
    uniforms.extend(re.findall(r'"([^"]+)"', ul))

# 4. Extract FONTS from scripture.js L9
scr_txt = pathlib.Path("studio_src/scripture.js").read_text(encoding="utf-8", errors="replace")
fonts_line = scr_txt.splitlines()[8]
# Parse JS object literal manually
fonts_match = re.search(r'var FONTS = (\{[^}]+\})', fonts_line)
fonts_js = re.sub(r'(\b\w+)\s*:', r'"\1":', fonts_match.group(1))
fonts = json.loads(fonts_js)

bundle = {
    "FRAG": frag,
    "POST": post_glsl,
    "UNIFORMS": uniforms,
    "FONTS": fonts,
}
pathlib.Path("poc_bundle.json").write_text(json.dumps(bundle), encoding="utf-8")
print("Wrote poc_bundle.json:", len(frag), "FRAG chars,", len(post_glsl), "POST chars,", len(uniforms), "uniforms,", len(fonts), "fonts")
