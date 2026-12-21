@echo off
chcp 65001 >nul
title Sauvegarde avant installation de Linux Mint
echo.
echo   Sauvegarde avant l'installation de Linux Mint.
echo   (l'installation effacera le disque dur)
echo.
echo   Verification de la cle USB ou du disque externe...
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0sauvegarde-windows-7.ps1"
echo.
pause
