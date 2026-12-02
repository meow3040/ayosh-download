# AYOSH - build the Windows version of the game on this PC and put it on the download site.
# Started by AYOSH-Windows-Build.bat from https://meow3040.github.io/ayosh-download/build.html
#
# 1. checks Unreal Engine 5.8 (Epic Games Launcher), installs git and the GitHub CLI with winget when missing
# 2. signs in to GitHub in the browser (the game's code is in the private repository meow3040/ayosh)
# 3. uses the existing checkout (GitHub Desktop: Documents\GitHub\ayosh) or downloads the code
# 4. runs tools\release\windows_release.ps1 of the code: builds the game, the launcher and AYOSH-Setup.exe,
#    publishes them on the site and installs the hourly release agent (new versions then build by themselves)
$ErrorActionPreference = "Continue"
$Repo = "meow3040/ayosh"

function Say($text) { Write-Host ""; Write-Host "== $text" -ForegroundColor Magenta }
function Fail($text) { Write-Host ""; Write-Host "!! $text" -ForegroundColor Red; exit 1 }
function Refresh-Path { $env:Path = [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [Environment]::GetEnvironmentVariable("Path", "User") }
function Winget-Install($id) {
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) { Fail "winget is missing (Windows 10/11 'App Installer'): install $id by hand and run this again" }
    winget install --id $id -e --silent --accept-source-agreements --accept-package-agreements
    Refresh-Path
}

Say "AYOSH - Windows build"

Say "Unreal Engine 5.8"
$ue = $null
$key = Get-ItemProperty "HKLM:\SOFTWARE\EpicGames\Unreal Engine\5.8" -ErrorAction SilentlyContinue
if ($key) { $ue = $key.InstalledDirectory }
if (-not $ue) { $ue = "C:\Program Files\Epic Games\UE_5.8" }
if (-not (Test-Path (Join-Path $ue "Engine\Build\BatchFiles\RunUAT.bat"))) {
    Fail "Unreal Engine 5.8 was not found. Install it from the Epic Games Launcher (Unreal Engine > Library > 5.8), then run this again."
}
Write-Host $ue
if (Get-Process UnrealEditor -ErrorAction SilentlyContinue) { Fail "Close every Unreal Editor window first, then run this again." }

Say "git and the GitHub CLI"
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { Winget-Install "Git.Git" }
if (-not (Get-Command gh -ErrorAction SilentlyContinue)) { Winget-Install "GitHub.cli" }
if (-not (Get-Command gh -ErrorAction SilentlyContinue)) { Fail "the GitHub CLI did not install; open a new window and run this again" }
gh auth status 2>$null | Out-Null
if ($LASTEXITCODE) {
    Write-Host "A browser opens: sign in to GitHub with the account that owns $Repo."
    gh auth login -h github.com -p https --web
    if ($LASTEXITCODE) { Fail "GitHub sign-in failed" }
}
gh auth setup-git 2>$null | Out-Null

Say "the game's code"
$docs = [Environment]::GetFolderPath("MyDocuments")
$candidates = @(
    (Join-Path $docs "GitHub\ayosh"),
    (Join-Path $env:USERPROFILE "Documents\GitHub\ayosh"),
    (Join-Path $env:USERPROFILE "OneDrive\Documents\GitHub\ayosh"),
    (Join-Path $env:USERPROFILE "AYOSH-build\ayosh")
)
$root = $candidates | Where-Object { Test-Path (Join-Path $_ "unreal\Ayosh\Ayosh.uproject") } | Select-Object -First 1
if ($root) {
    Write-Host "using $root"
} else {
    $root = Join-Path $env:USERPROFILE "AYOSH-build\ayosh"
    Write-Host "downloading the code (several GB) to $root"
    New-Item -ItemType Directory -Force (Split-Path $root) | Out-Null
    gh repo clone $Repo $root
    if ($LASTEXITCODE) { Fail "could not download $Repo (does this GitHub account have access to it?)" }
}

Say "build and publish (the first time about an hour)"
& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $root "tools\release\windows_release.ps1")
if ($LASTEXITCODE) { Fail "the build stopped; the log is in $root\logs\release" }
Say "done - the Windows version is on https://meow3040.github.io/ayosh-download/"
