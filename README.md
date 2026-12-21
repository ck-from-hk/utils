# utils

單檔離線小工具，全部喺瀏覽器本機處理，唔上傳任何檔案。可以直接喺網頁用，亦可以下載單一 HTML 檔離線用（`file://`）。

Single-file offline utilities. Everything runs locally in your browser; no file is uploaded. Use them online, or download the single HTML file and open it offline (`file://`).

## 工具 Tools

- **HEIC 批次轉換 v0.8rc** (`heic/`) — HEIC/HEIF 批次轉 JPG／合併 PDF／逐檔 PDF，支援混合一般圖片。內嵌 libheif（LGPL-3.0）。
  HEIC/HEIF batch conversion to JPG / merged PDF / per-file PDF, mixed images supported. Embeds libheif (LGPL-3.0).
- **影片批次轉換 v0.8rc** (`video/`) — 手機／相機影片（1080p）轉兼容 MP4＋壓細分享版，桌面平行、手機單線。內嵌 ffmpeg.wasm core（GPL-2.0-or-later）。
  Phone/camera video (1080p) to compatible MP4 + compressed share version; desktop parallel, mobile single-thread. Embeds the ffmpeg.wasm core (GPL-2.0-or-later).

## 結構 Layout

每個工具目錄：`index.html` 係可直接用嘅單檔版；`src.html` 係源碼（Base64 佔位符）；`build.sh`／`build.ps1` 將 vendor 檔案 gzip+Base64 注入 src 生成單檔；`vendor/` 放第三方 JS 同授權文本。

Each tool directory: `index.html` is the ready-to-use single file; `src.html` is the source (Base64 placeholders); `build.sh` / `build.ps1` inject the vendor files (gzip+Base64) into the source; `vendor/` holds third-party JS and licence texts.

註：vendor 嘅 `.wasm` 二進位檔無放入 repo（體積同上載限制）；單檔版已內嵌完整 WASM。自行重建時按各工具 README 所述版本取得對應 wasm 放回 `vendor/` 再行 build script。影片工具網上版因單檔 13.7MB 超過上載限制，`video/index.html` 係 loader，WASM Base64 分件放 `video/parts/`，功能同單檔版一致。

Loader 版點用：網上直接開網頁即可；本機用就成個 `video/` 資料夾一齊下載，保持 `index.html` 同 `parts/` 結構、唔好改名或搬走 parts，開 `index.html` 即可離線用。手機建議用網上版或 build script 生成嘅離線單檔版。

Note: vendor `.wasm` binaries are not in this repo (size/upload limits); the single-file builds already embed the full WASM. To rebuild, fetch the wasm version named in each tool's README into `vendor/`, then run the build script.

## 授權 Licence

Repo 根目錄 LICENSE 適用於本 repo 原創程式碼；第三方組件跟各自授權（見各 `vendor/` 授權文本）：libheif 為 LGPL-3.0，ffmpeg.wasm core 為 GPL-2.0-or-later，派發影片工具單檔時須遵守 GPL（附授權文本及對應源碼／建置方式，本 repo 即提供）。

The root LICENSE covers this repo's original code; third-party components keep their own licences (see each `vendor/`): libheif is LGPL-3.0, the ffmpeg.wasm core is GPL-2.0-or-later — distributing the video tool single file must comply with the GPL (licence text plus corresponding source/build method, which this repo provides).
