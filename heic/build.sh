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
for ph, path in [("__LIBHEIF_JS_GZ_B64__", "vendor/libheif.js"),
                 ("__LIBHEIF_WASM_GZ_B64__", "vendor/libheif.wasm")]:
    assert ph in html, f"placeholder {ph} not found in src.html"
    html = html.replace(ph, gz_b64(path))
out = pathlib.Path("dist/heic-batch-offline.html")
out.write_text(html, encoding="utf-8")
print(f"Done! Output: {out} ({out.stat().st_size/1024:.1f} KB)")
PY
