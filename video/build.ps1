# build.ps1 - Pure ASCII single-file bundler
# Injects gzip+base64 ffmpeg-core.js / ffmpeg-core.wasm into src.html placeholders.
$ErrorActionPreference = "Stop"

$srcPath  = Join-Path $PSScriptRoot "src.html"
$jsPath   = Join-Path $PSScriptRoot "vendor\ffmpeg-core.js"
$wasmPath = Join-Path $PSScriptRoot "vendor\ffmpeg-core.wasm"
$outDir   = Join-Path $PSScriptRoot "dist"
$outPath  = Join-Path $outDir "video-batch-offline.html"

function ConvertTo-GzipBase64([string]$filePath) {
    $raw = [System.IO.File]::ReadAllBytes($filePath)
    $ms = New-Object System.IO.MemoryStream
    $gz = New-Object System.IO.Compression.GzipStream(
        $ms,
        [System.IO.Compression.CompressionLevel]::Optimal
    )
    $gz.Write($raw, 0, $raw.Length)
    $gz.Close()
    $b64 = [System.Convert]::ToBase64String($ms.ToArray())
    $ms.Dispose()
    return $b64
}

Write-Host "Compressing ffmpeg-core.js and ffmpeg-core.wasm..."
$jsB64   = ConvertTo-GzipBase64 $jsPath
$wasmB64 = ConvertTo-GzipBase64 $wasmPath

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$html = [System.IO.File]::ReadAllText($srcPath, $utf8NoBom)

if (-not $html.Contains("__CORE_JS_GZ_B64__") -or -not $html.Contains("__CORE_WASM_GZ_B64__")) {
    throw "Placeholders not found in src.html"
}

$html = $html.Replace("__CORE_JS_GZ_B64__", $jsB64)
$html = $html.Replace("__CORE_WASM_GZ_B64__", $wasmB64)

if (-not (Test-Path $outDir)) { New-Item -ItemType Directory -Path $outDir | Out-Null }
[System.IO.File]::WriteAllText($outPath, $html, $utf8NoBom)

$sizeMB = [Math]::Round((Get-Item $outPath).Length / 1MB, 2)
Write-Host "Done! Output: $outPath ($sizeMB MB)"
