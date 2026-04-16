@echo off
chcp 65001 >nul
:: Dispatch to Codex.
:: Always write the briefing to briefing-temp.txt before running this script.
:: Never pass an inline briefing — special characters and newlines will break the command.
::
:: Usage: to-codex.bat "Read briefing-temp.txt immediately. It contains your complete instructions. Do not read any other files first."

setlocal
cd /d "%~dp0\.."
cd ..
codex --sandbox workspace-write -a never exec --skip-git-repo-check %*
endlocal
