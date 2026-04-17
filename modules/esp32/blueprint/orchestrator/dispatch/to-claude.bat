@echo off
chcp 65001 >nul
:: Dispatch to a fresh Claude process for ESP32 firmware work.
:: Always write the briefing to briefing-temp.txt before running this script.

setlocal
cd /d "%~dp0\.."
cd ..
claude --permission-mode dontAsk %*
endlocal
