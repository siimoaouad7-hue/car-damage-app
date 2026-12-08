@echo off
rem Double-clic : démarre le backend + l'app web MaScan et ouvre le navigateur.
rem Option : start_mascan.bat -Rebuild  (reconstruit l'app web)
chcp 65001 >nul
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\start_mascan.ps1" %*
