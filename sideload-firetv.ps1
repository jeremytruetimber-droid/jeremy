param(
    [string]$FireTvIp
)
$ErrorActionPreference = 'Stop'
$ProjectDir = $PSScriptRoot
$ApkPath = Join-Path $ProjectDir 'TiviStream-FireTV.apk'
$Adb = Join-Path $env:LOCALAPPDATA 'Android\Sdk\platform-tools\adb.exe'

if (-not (Test-Path $ApkPath)) {
    throw "APK not found at $ApkPath. Run .\install-and-build-apk.ps1 first."
}
if (-not (Test-Path $Adb)) {
    $adbCmd = Get-Command adb -ErrorAction SilentlyContinue
    if ($adbCmd) { $Adb = $adbCmd.Source } else { throw 'ADB not found. Run .\install-and-build-apk.ps1 first.' }
}

if (-not $FireTvIp) {
    $FireTvIp = Read-Host 'Enter your Fire TV IP address (Settings > My Fire TV > About > Network)'
}
$FireTvIp = $FireTvIp.Trim()
if (-not $FireTvIp) { throw 'Fire TV IP address is required.' }

Write-Host "Connecting to Fire TV at $FireTvIp`:5555..." -ForegroundColor Cyan
& $Adb connect "$FireTvIp`:5555"
Write-Host 'If a prompt appears on your TV ("Allow USB debugging?"), check "Always allow" and press OK.' -ForegroundColor Yellow
Start-Sleep -Seconds 2
& $Adb -s "$FireTvIp`:5555" install -r $ApkPath
if ($LASTEXITCODE -eq 0) {
    Write-Host 'Installed TiviStream on your Fire TV! Launching app...' -ForegroundColor Green
    & $Adb -s "$FireTvIp`:5555" shell am start -n com.tivistream.firetv/.MainActivity
} else {
    Write-Host 'Install failed. Make sure ADB Debugging is ON (Settings > My Fire TV > Developer Options > ADB Debugging).' -ForegroundColor Red
}
