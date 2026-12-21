#!/bin/sh
# build.sh - single-file bundler (macOS / Linux equivalent of build.ps1)
set -eu
cd "$(dirname "$0")"
mkdir -p dist
python3 - <<'PY'
import base64, gzip, pathlib
def gz_b64(p):
    return base64.b64encode(gzip.compress(pathlib.Path(p).read_bytes(), 9)).decode()
html = pathlib.Path("src.html").read_text(encoding="utf-8")
for ph, path in [("__CORE_JS_GZ_B64__", "vendor/ffmpeg-core.js"),
                 ("__CORE_WASM_GZ_B64__", "vendor/ffmpeg-core.wasm")]:
    assert ph in html, f"placeholder {ph} not found in src.html"
    html = html.replace(ph, gz_b64(path))
out = pathlib.Path("dist/video-batch-offline.html")
out.write_text(html, encoding="utf-8")
print(f"Done! Output: {out} ({out.stat().st_size/1048576:.2f} MB)")
PY
