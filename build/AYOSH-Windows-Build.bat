@echo off
rem AYOSH - builds the Windows version of the game on this PC and puts it on the download site.
rem Needs Unreal Engine 5.8 (Epic Games Launcher) and a GitHub account with access to the game's code.
rem It downloads and runs https://meow3040.github.io/ayosh-download/build/windows-build.ps1
title AYOSH - Windows build
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ProgressPreference='SilentlyContinue'; $f=Join-Path $env:TEMP 'ayosh-windows-build.ps1'; Invoke-WebRequest -UseBasicParsing ('https://meow3040.github.io/ayosh-download/build/windows-build.ps1?t=' + (Get-Date).Ticks) -OutFile $f; & powershell -NoProfile -ExecutionPolicy Bypass -File $f"
echo.
pause
