@echo off
rem Speaks test lines so you can check your sound: Claude, then a pilot radio call (Ryan if the pilot voice is installed).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0claude_voice.ps1" -Test "Claude voice online, sir. Reporting for duty! Move it, recruit!"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0claude_voice.ps1" -TestPilot "London tower, East Hurricane, request landing runway zero one."
