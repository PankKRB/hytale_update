@echo off
cd /d "%~dp0"
powershell -Command "Write-Host 'Updating Launcher from GitHub...' -ForegroundColor Yellow"
curl -L -o "HytaleLauncherWrapper.ps1" "https://raw.githubusercontent.com/PankKRB/hytale_update/main/HytaleLauncherWrapper.ps1"

powershell -ExecutionPolicy Bypass -File "HytaleLauncherWrapper.ps1"
