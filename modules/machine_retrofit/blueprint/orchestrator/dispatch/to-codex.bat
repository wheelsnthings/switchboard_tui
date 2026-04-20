@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0\.."
cd ..
codex --sandbox workspace-write -a never exec --skip-git-repo-check %*
endlocal
