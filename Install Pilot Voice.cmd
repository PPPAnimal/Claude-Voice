@echo off
rem Downloads the optional Ryan pilot voice (about 63 MB) from its original source. Needs Install Better Voice first.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install_ryan.ps1"
pause
