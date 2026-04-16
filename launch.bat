@echo off
setlocal
set "SCRIPT_DIR=%~dp0"
start "" powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -WindowStyle Maximized -File "%SCRIPT_DIR%app\menu.ps1"
endlocal
