@echo off
chcp 65001 >nul
:: Dispatch to Codex for ESP32 firmware work.
:: Always write the briefing to briefing-temp.txt before running this script.

setlocal
cd /d "%~dp0\.."
cd ..
codex --sandbox workspace-write -a never exec --skip-git-repo-check %*
endlocal
