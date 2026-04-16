@echo off
chcp 65001 >nul
:: Dispatch to a fresh Claude process.
:: Always write the briefing to briefing-temp.txt before running this script.
:: Never pass an inline briefing — special characters and newlines will break the command.
::
:: Usage: to-claude.bat "Read briefing-temp.txt for your complete task briefing and instructions."

setlocal
cd /d "%~dp0\.."
cd ..
claude --permission-mode dontAsk %*
endlocal
