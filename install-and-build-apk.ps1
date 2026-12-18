# Installs JDK 17, Android SDK (API 34), and Gradle 8.9 in user space (no admin required),
# then runs unit tests and builds TiviStream-FireTV.apk.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$ProjectDir = $PSScriptRoot
$JdkDir = Join-Path $env:USERPROFILE '.jdks\temurin-17'
$SdkDir = Join-Path $env:LOCALAPPDATA 'Android\Sdk'
$CmdlineDir = Join-Path $SdkDir 'cmdline-tools\latest'
$GradleHome = Join-Path $env:USERPROFILE '.gradle\gradle-8.9'

Write-Host '=== TiviStream Fire TV — Toolchain Installer & APK Builder ===' -ForegroundColor Cyan

# 1. Eclipse Temurin JDK 17
$JavaExe = Join-Path $JdkDir 'bin\java.exe'
if (-not (Test-Path $JavaExe)) {
    Write-Host '[1/5] Downloading Eclipse Temurin JDK 17...' -ForegroundColor Yellow
    New-Item -ItemType Directory -Force -Path (Split-Path $JdkDir) | Out-Null
    $jdkZip = Join-Path $env:TEMP 'temurin-17.zip'
    Invoke-WebRequest -Uri 'https://api.adoptium.net/v3/binary/latest/17/ga/windows/x64/jdk/hotspot/normal/eclipse' -OutFile $jdkZip
    $tmpExtract = Join-Path $env:USERPROFILE '.jdks\_extract17'
    if (Test-Path $tmpExtract) { Remove-Item -Recurse -Force $tmpExtract }
    Expand-Archive -Path $jdkZip -DestinationPath $tmpExtract -Force
    $inner = Get-ChildItem $tmpExtract -Directory | Select-Object -First 1
    if (Test-Path $JdkDir) { Remove-Item -Recurse -Force $JdkDir }
    Move-Item -Path $inner.FullName -Destination $JdkDir
    Remove-Item -Recurse -Force $tmpExtract
    Remove-Item -Force $jdkZip
}
Write-Host "JDK 17 ready: $JavaExe" -ForegroundColor Green

$env:JAVA_HOME = $JdkDir
$env:ANDROID_HOME = $SdkDir
$env:ANDROID_SDK_ROOT = $SdkDir

# 2. Android SDK Command-Line Tools
$SdkManager = Join-Path $CmdlineDir 'bin\sdkmanager.bat'
if (-not (Test-Path $SdkManager)) {
    Write-Host '[2/5] Downloading Android SDK Command-Line Tools...' -ForegroundColor Yellow
    New-Item -ItemType Directory -Force -Path (Join-Path $SdkDir 'cmdline-tools') | Out-Null
    $cliZip = Join-Path $env:TEMP 'android-cmdline-tools.zip'
    Invoke-WebRequest -Uri 'https://dl.google.com/android/repository/commandlinetools-win-11076708_latest.zip' -OutFile $cliZip
    $tmpSdk = Join-Path $SdkDir 'cmdline-tools\_tmp'
    if (Test-Path $tmpSdk) { Remove-Item -Recurse -Force $tmpSdk }
    Expand-Archive -Path $cliZip -DestinationPath $tmpSdk -Force
    if (Test-Path $CmdlineDir) { Remove-Item -Recurse -Force $CmdlineDir }
    Move-Item -Path (Join-Path $tmpSdk 'cmdline-tools') -Destination $CmdlineDir
    Remove-Item -Recurse -Force $tmpSdk
    Remove-Item -Force $cliZip
}
Write-Host "SDK Manager ready: $SdkManager" -ForegroundColor Green

# 3. Install platform-tools (ADB), Android 34 platform & build-tools
$AndroidJar = Join-Path $SdkDir 'platforms\android-34\android.jar'
$Aapt2 = Join-Path $SdkDir 'build-tools\34.0.0\aapt2.exe'
$Adb = Join-Path $SdkDir 'platform-tools\adb.exe'
if (-not ((Test-Path $AndroidJar) -and (Test-Path $Aapt2) -and (Test-Path $Adb))) {
    Write-Host '[3/5] Installing Android 34 SDK, Build Tools 34.0.0 & ADB...' -ForegroundColor Yellow
    $yesLines = 1..30 | ForEach-Object { 'y' }
    $yesLines | & $SdkManager --licenses | Out-Null
    & $SdkManager 'platform-tools' 'platforms;android-34' 'build-tools;34.0.0'
    if ($LASTEXITCODE -ne 0) { throw 'sdkmanager failed' }
}
Write-Host 'Android SDK packages ready.' -ForegroundColor Green

# Write local.properties
$escapedSdk = $SdkDir.Replace('\', '\\')
Set-Content -Path (Join-Path $ProjectDir 'local.properties') -Value "sdk.dir=$escapedSdk" -Encoding ASCII

# 4. Gradle 8.9 & Wrapper
$GradlewBat = Join-Path $ProjectDir 'gradlew.bat'
if (-not (Test-Path $GradlewBat)) {
    $GradleBat = Join-Path $GradleHome 'gradle-8.9\bin\gradle.bat'
    if (-not (Test-Path $GradleBat)) {
        Write-Host '[4/5] Downloading Gradle 8.9...' -ForegroundColor Yellow
        New-Item -ItemType Directory -Force -Path $GradleHome | Out-Null
        $gZip = Join-Path $env:TEMP 'gradle-8.9-bin.zip'
        Invoke-WebRequest -Uri 'https://services.gradle.org/distributions/gradle-8.9-bin.zip' -OutFile $gZip
        Expand-Archive -Path $gZip -DestinationPath $GradleHome -Force
        Remove-Item -Force $gZip
    }
    Push-Location $ProjectDir
    try {
        & $GradleBat wrapper --gradle-version 8.9
        if ($LASTEXITCODE -ne 0) { throw 'gradle wrapper generation failed' }
    } finally {
        Pop-Location
    }
}
Write-Host 'Gradle wrapper ready.' -ForegroundColor Green

# 5. Test & Build APK
Write-Host '[5/5] Running unit tests and compiling TiviStream-FireTV.apk...' -ForegroundColor Yellow
Push-Location $ProjectDir
try {
    & $GradlewBat testDebugUnitTest assembleDebug --no-daemon
    if ($LASTEXITCODE -ne 0) { throw 'Gradle build failed' }
} finally {
    Pop-Location
}

$BuiltApk = Join-Path $ProjectDir 'app\build\outputs\apk\debug\app-debug.apk'
$OutApk = Join-Path $ProjectDir 'TiviStream-FireTV.apk'
Copy-Item -Path $BuiltApk -Destination $OutApk -Force

Write-Host ''
Write-Host '=== APK VERIFICATION ===' -ForegroundColor Cyan
& $Aapt2 dump badging $OutApk | Select-String -Pattern 'package:|sdkVersion:|targetSdkVersion:|launchable-activity:|leanback-launchable-activity:'
Write-Host ''
Write-Host "SUCCESS! Ready-to-sideload APK created at:" -ForegroundColor Green
Write-Host "  $OutApk" -ForegroundColor White
Write-Host "Next: Run .\sideload-firetv.ps1 to install onto your Fire TV over Wi-Fi!" -ForegroundColor Cyan
