@echo off
rem Turns "start Claude Voice with Windows" on or off.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0toggle_startup.ps1"
timeout /t 4 >nul
