# 影片批次轉換器 v0.8rc（單檔離線）

手機／相機影片（1080p 為主）批次轉換，單一 HTML 檔、完全離線（`file://` 直接開），不上傳任何檔案。

## 輸出模式

- **兼容 MP4**：H.264 + AAC MP4，保持解像度／幀率（>1080p 縮至 1080p），CRF 18，faststart。輸入已是 H.264+AAC 的 MP4/MOV 且無旋轉標記時走快速封裝（stream copy，不重編）。
- **壓細分享**：H.264 + AAC MP4，CRF 28 + 碼率上限（1080p：4M/8M；720p 選項：2.5M/5M），faststart。
- **兩者**：每個輸入產生兩個輸出（`<名>_mp4.mp4`、`<名>_share.mp4`）。

## 處理方式

- 桌面平行：worker 數 = clamp(核心數−1, 1, 4)。任務數 ≥ worker 時批次平行；單條長片（≥60 秒）分段平行（視訊分段編碼、音訊成軌編一次、concat 合併，避免逐段 AAC 的空隙／漂移）。
- 手機／平板單 worker、ultrafast，大檔／大輸出有記憶體警告。
- 手機片處理：旋轉標記套用後清除、可變幀率正規化為固定幀率（上限 60）、音訊 48kHz AAC。HDR／Dolby Vision 會警告，輸出 SDR（顏色可能變淡）。
- 輸入：MP4 / MOV / M4V / MTS / M2TS / MKV / WebM / AVI，拖放（含資料夾）、選檔、貼上；自然排序、上下移、刪除。
- 輸出逐個下載，或全部打包 ZIP（Store 模式，零依賴實作）。
- WebCodecs H.264 硬件編碼只做探測顯示。
- 介面繁／简／EN，跟隨系統深淺色；設定存 localStorage（`file://` 不允許時自動略過）。

## 檔案結構

- `src.html` — 原始碼（佔位符 `__CORE_JS_GZ_B64__` / `__CORE_WASM_GZ_B64__`）
- `vendor/ffmpeg-core.js` / `vendor/ffmpeg-core.wasm` — @ffmpeg/core 0.12.10 單線程版（原裝，未精簡）
- `vendor/LICENSE-GPL-2.0.txt` — GPL-2.0 全文
- `build.sh` / `build.ps1` — 將 core gzip+Base64 注入 src.html，產出 `dist/video-batch-offline.html`（約 13.6 MB；精簡 core 可降至約 2.5–3 MB，未做）
- `test/` — VM 測試腳本與測試片（不隨發佈包）

建置：`./build.sh`（macOS/Linux）或 `powershell -File build.ps1`（Windows）。

## Loader 版（網上版）點用

網上版 `index.html` 係 loader：轉碼核心 Base64 分件放喺 `parts/`（js 1 件＋wasm 10 件），loader 載入後拼返完整核心，功能同單檔版一致。

- 網上用：直接開網頁即可，parts 會自動載入。
- 本機用 loader 版：成個資料夾一齊下載，**保持 `index.html` 同 `parts/` 結構、唔好改名或搬走 parts**，直接開 `index.html`（`file://`）即可離線用。
- 本機用單檔版：用 build script 生成 `dist/video-batch-offline.html`，一個檔邊度開都得；手機建議用單檔版或網上版（iOS「檔案」開本地資料夾未必載到 parts）。

## 授權

轉碼核心 FFmpeg / @ffmpeg/core 為 **GPL-2.0-or-later**（含 libx264）。本工具的 HTML 檔內嵌了該核心；**把 HTML 派給其他人即屬分發**，須同時提供 GPL 文本（見 `vendor/LICENSE-GPL-2.0.txt`，頁尾亦有標示）及對應源碼／建置方式（FFmpeg 與 ffmpeg.wasm 的公開源碼庫，版本見頁尾）。整個檔案以 GPL-2.0-or-later 授權最穩妥。此為工程說明，非法律意見。


## 已知限制

- 輸出全份存於瀏覽器記憶體：超長／超大輸出（桌面 >約 1.5GB、手機 >約 100MB）可能超出記憶體上限，介面會警告但不阻止。
- 手機軟編 1080p 較慢。
- HDR 轉 SDR 無色調映射最佳化，顏色可能變淡。
