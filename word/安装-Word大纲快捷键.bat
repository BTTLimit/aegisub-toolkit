@echo off
chcp 65001 >nul
setlocal
echo ==================================================
echo   Word outline shortcuts: Alt+Right / Alt+Left / Alt+Down
echo   Quit Word completely before running this.
echo ==================================================
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0set-word-outline-shortcuts.ps1" %*
echo.
echo Press any key to close...
pause >nul
