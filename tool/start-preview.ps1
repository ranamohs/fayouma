param([switch]$Rebuild)
$ErrorActionPreference = 'Stop'
Push-Location (Join-Path $PSScriptRoot '..')
try {
    if ($Rebuild -or !(Test-Path 'build/web/main.dart.js')) {
        $flutter = if (Test-Path '../flutter-sdk/bin/flutter.bat') {
            '../flutter-sdk/bin/flutter.bat'
        } else { 'flutter' }
        & $flutter build web --target lib/main_preview.dart --base-href /phone/ --dart-define=DIRECTORY_PREVIEW=true --no-web-resources-cdn --pwa-strategy=none
        if ($LASTEXITCODE -ne 0) { throw 'Flutter web build failed.' }
    }
    Write-Host 'Open http://127.0.0.1:8181/ in Chrome. Ctrl+C stops the preview.'
    & node.exe tool/preview.mjs
} finally {
    Pop-Location
}
