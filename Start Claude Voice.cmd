@echo off
rem Starts Claude Voice in the background (no window). Run "Stop Claude Voice.cmd" to stop it.
start "" /min powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0claude_voice.ps1"
echo Claude Voice is running in the background. Start Arma 3 and play; you will hear the AI commander.
timeout /t 4 >nul
