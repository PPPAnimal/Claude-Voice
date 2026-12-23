@echo off
rem Stops Claude Voice.
set P=%LOCALAPPDATA%\ClaudeVoice\claude_voice.pid
if exist "%P%" (
  for /f %%i in (%P%) do taskkill /F /PID %%i >nul 2>&1
  del "%P%"
  echo Claude Voice stopped.
) else (
  echo Claude Voice is not running.
)
timeout /t 3 >nul
