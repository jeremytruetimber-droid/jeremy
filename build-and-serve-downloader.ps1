$ErrorActionPreference = 'Stop'
$ProjectDir = $PSScriptRoot
$ApkPath = Join-Path $ProjectDir 'TiviStream-FireTV.apk'

if (-not (Test-Path $ApkPath)) {
    Write-Host 'TiviStream-FireTV.apk not found yet — building it first...' -ForegroundColor Yellow
    & (Join-Path $ProjectDir 'install-and-build-apk.ps1')
}

if (-not (Test-Path $ApkPath)) {
    throw "APK build did not produce $ApkPath"
}

Write-Host ''
Write-Host 'Starting local HTTP server for Fire TV Downloader app...' -ForegroundColor Cyan
Write-Host 'If Windows Defender Firewall asks, click "Allow access" on Private networks.' -ForegroundColor Yellow
& node (Join-Path $ProjectDir 'serve-for-downloader.mjs')
