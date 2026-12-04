@echo off
rem Double-clic : démarre le backend + l'app web AutoScan et ouvre le navigateur.
rem Option : start_autoscan.bat -Rebuild  (reconstruit l'app web)
chcp 65001 >nul
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\start_autoscan.ps1" %*
