@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0\.."
cd ..
claude --permission-mode dontAsk %*
endlocal
