$ErrorActionPreference = 'Stop'
$ProjectDir = $PSScriptRoot
$env:JAVA_HOME = Join-Path $env:USERPROFILE '.jdks\temurin-17'
$env:ANDROID_HOME = Join-Path $env:LOCALAPPDATA 'Android\Sdk'

Push-Location $ProjectDir
try {
    .\gradlew.bat testDebugUnitTest assembleDebug --no-daemon
    if ($LASTEXITCODE -ne 0) { throw 'Build failed' }
} finally {
    Pop-Location
}

Copy-Item -Path (Join-Path $ProjectDir 'app\build\outputs\apk\debug\app-debug.apk') -Destination (Join-Path $ProjectDir 'TiviStream-FireTV.apk') -Force
Write-Host 'Built TiviStream-FireTV.apk successfully!' -ForegroundColor Green
