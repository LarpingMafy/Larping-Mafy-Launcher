@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0restore-cursor.ps1"
if errorlevel 1 pause
