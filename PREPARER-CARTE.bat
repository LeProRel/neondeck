@echo off
rem NeonDeck OS - double-clique ici APRES avoir flashe la carte avec Raspberry Pi Imager
chcp 65001 >nul
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0preparer-carte.ps1" %*
echo.
pause
