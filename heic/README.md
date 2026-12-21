# HEIC 批次轉換器 v0.8rc（單檔離線版）

`dist/heic-batch-offline.html` 是成品：單一 HTML 檔（約 717 KB），
雙擊以 `file://` 開啟即可，完全離線，不上傳任何檔案。

功能：HEIC / HEIF 批次轉 JPG（多張打包 ZIP）、合併成一份 PDF、
或每張一份 PDF（打包 ZIP）；A4（自動橫直向）或貼合相片比例頁面；
長邊上限、JPEG 品質可調；拖放（連資料夾）、選檔、貼上；
自然排序＋上移／下移／刪除；串行逐張處理防記憶體爆滿，可中途取消；
EXIF／iPhone 旋轉自動套用，Display P3 相片轉 sRGB；輸出檔名自動消毒；
繁體／简体／English 介面，深淺色跟隨系統。

## 架構

唯一外部依賴是內嵌的 libheif 解碼核心，其餘零依賴：

- `vendor/libheif.js` + `vendor/libheif.wasm`（libheif-js 1.23.7）
  分開 Gzip + Base64 內嵌，需要時才以 `DecompressionStream('gzip')`
  解壓並以 `{ wasmBinary }` 初始化，不觸發任何 fetch。
- 解碼分流：先試瀏覽器原生 `createImageBitmap`
  （Safari 硬件解 HEIC；其他瀏覽器處理混入的 JPG/PNG/WebP），
  失敗且 ftyp 品牌屬 HEIC 才用 WASM。
- PDF：瀏覽器產出的 JPEG 直接以 `/DCTDecode` 寫入 PDF 1.4，
  免重編碼、零二次損耗，不需 jsPDF。
- ZIP：JPEG 已壓縮，用 Store 模式封裝，UTF-8 檔名旗標防中文亂碼，
  不需 JSZip。

## 重新組裝

改 `src.html`（內含 `__LIBHEIF_JS_GZ_B64__` / `__LIBHEIF_WASM_GZ_B64__`
佔位符）後執行其一：

- Windows：`powershell -ExecutionPolicy Bypass -File build.ps1`
- macOS / Linux：`sh build.sh`

更新 libheif：從 npm `libheif-js` 取 `libheif-wasm/libheif.js` 與
`libheif-wasm/libheif.wasm` 覆蓋 `vendor/` 內同名檔，再重新組裝。

## 授權

libheif / libheif-js 為 LGPL-3.0（見 `vendor/LICENSE-libheif.txt`）。
公開發布時請連同 `src.html`、`build.ps1` / `build.sh` 與 `vendor/`
一併公開，讓使用者可自行替換 WASM 核心。
