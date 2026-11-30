# Compila e instala MiniDesk (agente Windows x64 + app Android APK)
param(
    [switch]$SkipInstall
)

$ErrorActionPreference = 'Stop'

$root = $PSScriptRoot
$toolsDir = "$env:LOCALAPPDATA\MiniDesk-Tools"
$installDir = "$env:LOCALAPPDATA\MiniDesk\app"

# Detect .NET SDK (portable or system PATH)
$dotnet = "$toolsDir\dotnet\dotnet.exe"
if (-not (Test-Path $dotnet)) {
    $cmd = Get-Command dotnet -ErrorAction SilentlyContinue
    if ($cmd) { $dotnet = $cmd.Source }
    else { throw "No se encontro .NET 10 SDK. Instalalo desde https://dotnet.microsoft.com/download" }
}

# Detect JDK 17 (portable or JAVA_HOME)
$jdk = "$toolsDir\jdk-17"
if (-not (Test-Path "$jdk\bin\java.exe")) {
    if ($env:JAVA_HOME -and (Test-Path "$env:JAVA_HOME\bin\java.exe")) { $jdk = $env:JAVA_HOME }
    else { throw "No se encontro JDK 17. Define JAVA_HOME o instalalo en $toolsDir\jdk-17" }
}

# Detect Android SDK (ANDROID_HOME, ANDROID_SDK_ROOT or default Windows location)
$sdkRoot = @($env:ANDROID_HOME, $env:ANDROID_SDK_ROOT, "$env:LOCALAPPDATA\Android\Sdk") |
    Where-Object { $_ -and (Test-Path $_) } |
    Select-Object -First 1
if (-not $sdkRoot) {
    throw "No se encontro Android SDK. Define ANDROID_HOME o instala Android SDK Platform 35."
}

Write-Host "`n==> [1/3] Compilando MiniDeskAgent.exe (Windows x64)..." -ForegroundColor Cyan
$pubDir = Join-Path $root "dist\win-x64"
& $dotnet publish (Join-Path $root "agent\PhoneBox.Agent\PhoneBox.Agent.csproj") `
    -f net10.0-windows10.0.19041.0 -c Release -r win-x64 --self-contained true `
    -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true `
    -o $pubDir
if ($LASTEXITCODE -ne 0) { throw "Error compilando MiniDeskAgent.exe" }

Write-Host "`n==> [2/3] Compilando MiniDesk.apk (Android)..." -ForegroundColor Cyan
$env:JAVA_HOME = $jdk
$env:ANDROID_HOME = $sdkRoot
$env:ANDROID_SDK_ROOT = $sdkRoot
$localProps = Join-Path $root "android\local.properties"
"sdk.dir=$($sdkRoot -replace '\\', '\\')" | Set-Content -Path $localProps -Encoding ASCII
Push-Location (Join-Path $root "android")
try {
    & .\gradlew.bat assembleRelease --no-daemon
    if ($LASTEXITCODE -ne 0) { throw "Error compilando MiniDesk.apk" }
} finally {
    Pop-Location
}
$apkSrc = Join-Path $root "android\app\build\outputs\apk\release\app-release.apk"
$apkDst = Join-Path $root "dist\MiniDesk.apk"
Copy-Item -Path $apkSrc -Destination $apkDst -Force

if (-not $SkipInstall) {
    Write-Host "`n==> [3/3] Instalando MiniDeskAgent.exe en $installDir ..." -ForegroundColor Cyan
    Get-Process MiniDeskAgent -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 500
    New-Item -ItemType Directory -Force -Path $installDir | Out-Null
    Copy-Item -Path (Join-Path $pubDir "*") -Destination $installDir -Recurse -Force
}

Write-Host "`nOK  MiniDesk compilado correctamente:" -ForegroundColor Green
Write-Host "    Agente PC: $(Join-Path $pubDir 'MiniDeskAgent.exe')"
Write-Host "    App APK:   $apkDst"
